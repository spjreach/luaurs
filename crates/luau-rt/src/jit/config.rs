//! Environment-driven configuration for the tracing JIT.
//!
//! Configuration is captured once when the JIT state is first initialized;
//! changing environment variables afterwards does not affect a running state.

use std::path::PathBuf;
use std::sync::OnceLock;

use super::hotness::DEFAULT_HOTLOOP;

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct TraceConfig {
    /// Whether trace recording and execution are enabled (`LUAU_TRACE`).
    pub enabled: bool,
    /// Emit stable `[TRACE]` event lines (`LUAU_TRACE_LOG`).
    pub log: bool,
    /// Loop back-edge count required before recording (`LUAU_TRACE_HOTLOOP`).
    pub hotloop: u32,
    /// Maximum recorded IR instruction count (`LUAU_TRACE_MAXLEN`).
    pub max_trace_len: usize,
    /// Optional directory for installed trace IR (`LUAU_TRACE_DUMP`).
    pub dump_dir: Option<PathBuf>,
}

impl Default for TraceConfig {
    fn default() -> Self {
        Self {
            enabled: false,
            log: false,
            hotloop: DEFAULT_HOTLOOP,
            max_trace_len: luau_common::fflags::MAX_TRACE_LEN.default_value() as usize,
            dump_dir: None,
        }
    }
}

impl TraceConfig {
    /// Read the process settings captured by the fast flag registry.
    pub fn from_env() -> Self {
        use luau_common::fflags;
        fflags::initialize();
        Self {
            enabled: fflags::TRACE.get(),
            log: fflags::TRACE_LOG.get() != 0,
            hotloop: fflags::HOTLOOP.get() as u32,
            max_trace_len: fflags::MAX_TRACE_LEN.get() as usize,
            dump_dir: fflags::TRACE_DUMP.get().filter(|v| !v.is_empty()).map(PathBuf::from),
        }
    }

    pub fn global() -> &'static Self {
        static CONFIG: OnceLock<TraceConfig> = OnceLock::new();
        CONFIG.get_or_init(Self::from_env)
    }
}
