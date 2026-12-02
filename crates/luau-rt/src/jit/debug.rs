//! Optional tracing-JIT diagnostics (`LUAU_TRACE_LOG`, `LUAU_TRACE_DUMP`).

use std::fs;
use std::io;
use std::path::PathBuf;

use super::config::TraceConfig;
use super::trace::{AbortReason, Trace};

/// A stable diagnostic event emitted by the recorder/compiler.
#[derive(Clone, Copy, Debug)]
pub enum Event<'a> {
    TraceStart {
        id: u32,
        pc: u32,
    },
    TraceAbort {
        id: u32,
        pc: u32,
        reason: &'a AbortReason,
    },
    TraceCompiled {
        id: u32,
        pc: u32,
        insts: usize,
    },
    SideExit {
        id: u32,
        snap: u32,
    },
}

impl Event<'_> {
    /// Format the machine-readable line without the `[TRACE]` prefix.
    pub fn format(self) -> String {
        match self {
            Event::TraceStart { id, pc } => format!("start id={id} pc={pc}"),
            Event::TraceAbort { pc, reason, .. } => {
                format!("abort pc={pc} reason={}", abort_name(reason))
            }
            Event::TraceCompiled { id, pc, insts } => {
                format!("compiled id={id} pc={pc} insts={insts}")
            }
            Event::SideExit { id, snap } => format!("side_exit id={id} snap={snap}"),
        }
    }
}

/// Emit an event to stderr when `LUAU_TRACE_LOG` is enabled.
/// (`LUAU_TRACE_LOG=2` also prints why recordings abort, after the stable
/// fields)
pub fn log(event: Event<'_>) {
    if TraceConfig::global().log {
        static VERBOSE: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
        let verbose = *VERBOSE.get_or_init(|| std::env::var("LUAU_TRACE_LOG").is_ok_and(|v| v == "2"));
        let detail = match event {
            Event::TraceAbort { reason, .. } if verbose => match reason {
                AbortReason::UnsupportedOpcode(d) | AbortReason::UnsupportedType(d) => format!(" detail={}", d.replace(' ', "_")),
                AbortReason::Internal(d) => format!(" detail={}", d.replace(' ', "_")),
                _ => String::new(),
            },
            _ => String::new(),
        };
        eprintln!("[TRACE] {}{}", event.format(), detail);
    }
}

/// Write the IR to `trace-N.ir` when `LUAU_TRACE_DUMP` names a directory.
///
/// Returns the created path, `Ok(None)` when dumping is disabled, or the I/O
/// error if the directory/file could not be created. The caller decides how
/// to handle a diagnostic failure; it must not change trace execution.
pub fn dump_ir(trace: &Trace) -> io::Result<Option<PathBuf>> {
    let Some(dir) = TraceConfig::global().dump_dir.as_ref() else {
        return Ok(None);
    };
    fs::create_dir_all(dir)?;
    let path = dir.join(format!("trace-{}.ir", trace.id.0));
    fs::write(&path, trace.dump())?;
    Ok(Some(path))
}

fn abort_name(reason: &AbortReason) -> &'static str {
    match reason {
        AbortReason::UnsupportedOpcode(_) => "unsupported_opcode",
        AbortReason::UnsupportedType(_) => "unsupported_type",
        AbortReason::TooLong => "too_long",
        AbortReason::UnsupportedControlFlow => "unsupported_control_flow",
        AbortReason::LeftLoop => "left_loop",
        AbortReason::LeftFrame => "left_frame",
        AbortReason::InnerLoop { .. } => "inner_loop",
        AbortReason::Internal(_) => "internal",
    }
}

#[cfg(test)]
mod tests {
    use super::{AbortReason, Event};

    #[test]
    fn event_lines_have_stable_names_and_fields() {
        assert_eq!(
            Event::TraceStart { id: 2, pc: 17 }.format(),
            "start id=2 pc=17"
        );
        assert_eq!(
            Event::TraceCompiled {
                id: 2,
                pc: 17,
                insts: 8
            }
            .format(),
            "compiled id=2 pc=17 insts=8"
        );
        assert_eq!(
            Event::SideExit { id: 2, snap: 4 }.format(),
            "side_exit id=2 snap=4"
        );
        assert_eq!(
            Event::TraceAbort {
                id: 2,
                pc: 17,
                reason: &AbortReason::TooLong
            }
            .format(),
            "abort pc=17 reason=too_long"
        );
    }

    #[test]
    fn abort_detail_does_not_break_the_stable_log_format() {
        let reason = AbortReason::UnsupportedOpcode("SOME_OPCODE");
        assert_eq!(
            Event::TraceAbort {
                id: 1,
                pc: 3,
                reason: &reason
            }
            .format(),
            "abort pc=3 reason=unsupported_opcode"
        );
    }
}

/// `LUAU_TRACE_COUNT`: compiled traces count their entries and loop
/// iterations; a summary prints when the thread ends.
/// `LUAU_TRACE_TIME=1`: time spent recording, optimizing and generating
/// code, printed when the thread ends.
pub fn timing() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| std::env::var_os("LUAU_TRACE_TIME").is_some())
}

/// Nanoseconds spent: 0 recording, 1 optimizing, 2 generating code; 3
/// traces compiled; 4 of the code generation: the exit stubs.
pub static TIMES: [std::sync::atomic::AtomicU64; 5] = [const { std::sync::atomic::AtomicU64::new(0) }; 5];

/// Adds the time since `t0` to `TIMES[which]` (when timing).
pub fn add_time(which: usize, t0: Option<std::time::Instant>) {
    if let Some(t0) = t0 {
        TIME_REPORT.with(|_| {});
        TIMES[which].fetch_add(t0.elapsed().as_nanos() as u64, std::sync::atomic::Ordering::Relaxed);
    }
}

/// `Some(now)` when timing.
pub fn now() -> Option<std::time::Instant> {
    timing().then(std::time::Instant::now)
}

struct TimeReport;

impl Drop for TimeReport {
    fn drop(&mut self) {
        let g = |i: usize| TIMES[i].load(std::sync::atomic::Ordering::Relaxed);
        eprintln!(
            "[TIME] record {:.2} ms, optimize {:.2} ms, codegen {:.2} ms (exit stubs {:.2} ms), {} traces",
            g(0) as f64 / 1e6,
            g(1) as f64 / 1e6,
            g(2) as f64 / 1e6,
            g(4) as f64 / 1e6,
            g(3)
        );
    }
}

thread_local! {
    static TIME_REPORT: TimeReport = const { TimeReport };
}

/// Whether environment variable `$name` is set, looked up once (the
/// lookup is slow on Windows: these sit on recording and exit paths).
#[macro_export]
macro_rules! trace_flag {
    ($name:literal) => {{
        static F: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
        *F.get_or_init(|| std::env::var_os($name).is_some())
    }};
}

pub fn counting() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| std::env::var_os("LUAU_TRACE_COUNT").is_some())
}

static COUNTERS: [[std::sync::atomic::AtomicU32; 2]; 32768] = [const { [const { std::sync::atomic::AtomicU32::new(0) }, const { std::sync::atomic::AtomicU32::new(0) }] }; 32768];

/// Address of counter `which` (0 entries, 1 iterations) of trace `tag`.
pub fn counter(tag: u16, which: usize) -> usize {
    COUNT_REPORT.with(|_| {});
    &COUNTERS[tag as usize & 0x7fff][which] as *const _ as usize
}

struct CountReport;
impl Drop for CountReport {
    fn drop(&mut self) {
        let mut v: Vec<(u16, u32, u32)> = (0..32768u16)
            .map(|t| (t, COUNTERS[t as usize][0].load(std::sync::atomic::Ordering::Relaxed), COUNTERS[t as usize][1].load(std::sync::atomic::Ordering::Relaxed)))
            .filter(|x| x.1 > 0 || x.2 > 0)
            .collect();
        v.sort_by_key(|x| std::cmp::Reverse(x.1 as u64 + x.2 as u64));
        for (t, e, i) in v.iter().take(20) {
            eprintln!("[COUNT] tag={} entries={} iterations={}", t, e, i);
        }
    }
}
thread_local! {
    static COUNT_REPORT: CountReport = const { CountReport };
}
