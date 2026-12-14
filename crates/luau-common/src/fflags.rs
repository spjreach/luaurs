//! Process-wide fast flags. Initialize at a CLI, compiler or VM entry point
//! before using the lock-free numeric accessors.

use std::ffi::{OsStr, OsString};
use std::fmt;
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering::Relaxed};
use std::sync::{Mutex, Once, OnceLock};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Class {
    Feature,
    Tuning,
    Debug,
}

impl fmt::Display for Class {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(match self {
            Self::Feature => "feature",
            Self::Tuning => "tuning",
            Self::Debug => "debug",
        })
    }
}

#[derive(Clone, Copy)]
enum EnvBool {
    Present,
    Nonzero,
    One,
    Zero,
}

pub struct BoolFlag {
    default: bool,
    env: EnvBool,
    value: AtomicBool,
}

impl BoolFlag {
    const fn new(default: bool, env: EnvBool) -> Self {
        Self {
            default,
            env,
            value: AtomicBool::new(default),
        }
    }

    #[inline]
    pub fn get(&self) -> bool {
        self.value.load(Relaxed)
    }

    /// Override a flag for the conformance harness or a parser test.
    pub fn store(&self, value: bool, ordering: std::sync::atomic::Ordering) {
        self.value.store(value, ordering);
    }

    fn read_env(&self, value: OsString) {
        let enabled = match self.env {
            EnvBool::Present => true,
            EnvBool::Nonzero => value != "0",
            EnvBool::One => value == "1",
            EnvBool::Zero => value == "0",
        };
        self.store(enabled, Relaxed);
    }
}

pub struct IntFlag {
    default: u64,
    min: u64,
    max: u64,
    value: AtomicU64,
}

impl IntFlag {
    const fn new(default: u64, min: u64, max: u64) -> Self {
        Self {
            default,
            min,
            max,
            value: AtomicU64::new(default),
        }
    }

    #[inline]
    pub fn get(&self) -> u64 {
        self.value.load(Relaxed)
    }

    pub const fn default_value(&self) -> u64 {
        self.default
    }

    fn set(&self, value: &str) -> Result<(), String> {
        let parsed = value
            .parse::<u64>()
            .ok()
            .filter(|n| (self.min..=self.max).contains(n))
            .ok_or_else(|| format!("expected an integer in {}..={}", self.min, self.max))?;
        self.value.store(parsed, Relaxed);
        Ok(())
    }
}

pub struct FloatFlag {
    default: f64,
    value: AtomicU64,
}

impl FloatFlag {
    const fn new(default: f64) -> Self {
        Self {
            default,
            value: AtomicU64::new(default.to_bits()),
        }
    }

    #[inline]
    pub fn get(&self) -> f64 {
        f64::from_bits(self.value.load(Relaxed))
    }

    fn set(&self, value: &str) -> Result<(), String> {
        let value: f64 = value.parse().map_err(|_| "expected a number")?;
        self.value.store(value.to_bits(), Relaxed);
        Ok(())
    }
}

// Existing path and range diagnostics accept text. Publish an immutable
// snapshot on first use so subsequent reads never touch the setup mutex.
pub struct TextFlag {
    pending: Mutex<(bool, Option<OsString>)>,
    value: OnceLock<Option<OsString>>,
}

impl TextFlag {
    const fn new() -> Self {
        Self {
            pending: Mutex::new((false, None)),
            value: OnceLock::new(),
        }
    }

    pub fn get(&self) -> Option<&OsStr> {
        self.value
            .get_or_init(|| {
                let mut pending = self.pending.lock().unwrap();
                pending.0 = true;
                pending.1.take()
            })
            .as_deref()
    }

    fn set(&self, value: OsString) -> Result<(), String> {
        let mut pending = self.pending.lock().unwrap();
        if pending.0 {
            return Err("already in use".into());
        }
        pending.1 = Some(value);
        Ok(())
    }
}

enum Value {
    Bool(&'static BoolFlag),
    Int(&'static IntFlag),
    Float(&'static FloatFlag),
    Text(&'static TextFlag),
}

pub struct Flag {
    pub name: &'static str,
    pub alias: &'static str,
    pub description: &'static str,
    pub class: Class,
    value: Value,
}

impl Flag {
    pub fn default_value(&self) -> String {
        match self.value {
            Value::Bool(flag) => flag.default.to_string(),
            Value::Int(flag) => flag.default.to_string(),
            Value::Float(flag) => flag.default.to_string(),
            Value::Text(_) => "(unset)".into(),
        }
    }

    fn set(&self, value: &str) -> Result<(), String> {
        match self.value {
            Value::Bool(flag) => {
                let parsed = match value {
                    "true" | "1" => true,
                    "false" | "0" => false,
                    _ => return Err("expected true or false".into()),
                };
                flag.store(parsed, Relaxed);
                Ok(())
            }
            Value::Int(flag) => flag.set(value),
            Value::Float(flag) => flag.set(value),
            Value::Text(flag) => flag.set(value.into()),
        }
    }

    fn read_env(&self, value: OsString) {
        match self.value {
            Value::Bool(flag) => flag.read_env(value),
            Value::Text(flag) => {
                let _ = flag.set(value);
            }
            Value::Int(flag) if self.alias == "LUAU_TRACE_LOG" => {
                let level = if value == "0" {
                    0
                } else if value == "2" {
                    2
                } else {
                    1
                };
                flag.value.store(level, Relaxed);
            }
            Value::Int(_) | Value::Float(_) => {
                if let Some(value) = value.to_str() {
                    let _ = self.set(value);
                }
            }
        }
    }
}

macro_rules! registry {
    ($( $name:ident: $storage:ident / $kind:ident = $init:expr,
        $class:ident, $alias:literal, $description:literal; )*) => {
        $(#[allow(non_upper_case_globals)] pub static $name: $storage = $init;)*
        pub static FLAGS: &[Flag] = &[
            $(Flag {
                name: stringify!($name),
                alias: $alias,
                description: $description,
                class: Class::$class,
                value: Value::$kind(&$name),
            },)*
        ];
    };
}

pub const DEFAULT_HOTLOOP: u32 = 56;
pub const DEFAULT_GC_GOAL: i32 = 200;
pub const DEFAULT_GC_STEP_SIZE: i32 = 1;

registry! {
    DebugLuauUserDefinedClasses: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Feature, "", "Enable user-defined classes in parsing, bytecode and the VM";
    LuaursMatch: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Feature, "LUAU_MATCH", "Enable experimental match expressions and statements";
    LuaursDestructure: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Feature, "LUAU_DESTRUCTURE", "Enable experimental destructuring local declarations";
    LuaursIfLet: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Feature, "LUAU_IFLET", "Enable experimental if let statements";
    LuaursRanges: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Feature, "LUAU_RANGES", "Enable experimental range loops: for i in a..=b / a..b";
    LuaursAsync: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Feature, "LUAU_ASYNC", "Enable experimental async functions and await (built on the task library)";
    LuaursTry: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Feature, "LUAU_TRY", "Enable the experimental ? operator: return nil, err early";
    LuaursEnum: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Feature, "LUAU_ENUM", "Enable experimental enum declarations with payloads (table.enum), matched by match";
    LuaursGenerationalGC: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Feature, "LUAU_GENERATIONAL_GC", "Collect young objects during string churn on a large live heap";
    FixMathNoisePrecision: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Feature, "", "Reduce the inputs to math.noise to its periodic domain";
    HOTLOOP: IntFlag / Int = IntFlag::new(DEFAULT_HOTLOOP as u64, 0, u32::MAX as u64),
        Tuning, "LUAU_TRACE_HOTLOOP", "Loop back-edge count required to start a trace";
    HOTEXIT: IntFlag / Int = IntFlag::new(10, 0, u32::MAX as u64),
        Tuning, "", "Side exits required to start a side trace";
    EXIT_STORM_LIMIT: IntFlag / Int = IntFlag::new(16, 1, u32::MAX as u64),
        Tuning, "", "Short exits required to re-record a trace";
    LARGE_STORM_TRACE: IntFlag / Int = IntFlag::new(1024, 0, usize::MAX as u64),
        Tuning, "", "IR size above which an exit storm can flush a root trace";
    MAX_SIDE_TRACES: IntFlag / Int = IntFlag::new(256, 0, usize::MAX as u64),
        Tuning, "", "Side-recording limit per root trace";
    MAX_SIDE_TRACES_REDUCED: IntFlag / Int = IntFlag::new(64, 0, usize::MAX as u64),
        Tuning, "", "Side-recording limit when TRACE_SIDES64 is enabled";
    MAX_TRACE_LEN: IntFlag / Int = IntFlag::new(4000, 0, usize::MAX as u64),
        Tuning, "LUAU_TRACE_MAXLEN", "Maximum recorded IR instruction count";
    MAX_TRACES: IntFlag / Int = IntFlag::new(1000, 0, usize::MAX as u64),
        Tuning, "", "Maximum number of traces allowed before recording a root";
    TRACE_MAX_INLINE_DEPTH: IntFlag / Int = IntFlag::new(6, 0, usize::MAX as u64),
        Tuning, "", "Maximum trace recorder inlining depth";
    CARRY_MAX: IntFlag / Int = IntFlag::new(6, 0, 13),
        Tuning, "", "Maximum carried XMM registers per method JIT loop";
    CARRY_MAX_G: IntFlag / Int = IntFlag::new(3, 0, 6),
        Tuning, "", "Maximum carried general-purpose registers per method JIT loop";
    CARRY_TRIES: IntFlag / Int = IntFlag::new(4, 0, u32::MAX as u64),
        Tuning, "", "Maximum carry recompiles per loop";
    MAX_RECOMPILES: IntFlag / Int = IntFlag::new(24, 0, u32::MAX as u64),
        Tuning, "", "Maximum feedback recompiles per function";
    INLINE_THRESHOLD: IntFlag / Int = IntFlag::new(25, 0, 32_767),
        Tuning, "", "Bytecode compiler inlining cost threshold";
    INLINE_THRESHOLD_MAX_BOOST: IntFlag / Int = IntFlag::new(300, 0, 32_767),
        Tuning, "", "Maximum call-site boost to the bytecode inlining threshold";
    INLINE_DEPTH: IntFlag / Int = IntFlag::new(5, 0, usize::MAX as u64),
        Tuning, "", "Maximum bytecode compiler inlining depth";
    GC_GOAL: IntFlag / Int = IntFlag::new(DEFAULT_GC_GOAL as u64, 1, i32::MAX as u64),
        Tuning, "", "Target heap size as a percentage of live heap size";
    GC_STEP_SIZE: IntFlag / Int = IntFlag::new(DEFAULT_GC_STEP_SIZE as u64, 1, (i32::MAX >> 10) as u64),
        Tuning, "", "Allocation interval between GC steps in KiB";
    TRACE_TICK: IntFlag / Int = IntFlag::new(16, 0, u32::MAX as u64),
        Tuning, "LUAU_TRACE_TICK", "Threaded interpreter back-edge sampling interval";
    TRACE_REGS: IntFlag / Int = IntFlag::new(usize::MAX as u64, 0, usize::MAX as u64),
        Tuning, "LUAU_TRACE_REGS", "Register allocation limit for trace spill testing";
    TRACE_LOG: IntFlag / Int = IntFlag::new(0, 0, 2),
        Debug, "LUAU_TRACE_LOG", "Trace event log level (0 off, 1 events, 2 with abort reasons)";
    CODEGEN_OFF: IntFlag / Int = IntFlag::new(0, 0, u32::MAX as u64),
        Debug, "LUAU_CODEGEN_OFF", "Bitmask of method JIT code generation features to disable";
    TRACE_SHORTTRIP: FloatFlag / Float = FloatFlag::new(32.0),
        Tuning, "LUAU_TRACE_SHORTTRIP", "Minimum remaining loop iterations for trace entry";
    TRACE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Nonzero),
        Tuning, "LUAU_TRACE", "Enable the tracing JIT";
    TRACE_TIME: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_TIME", "Report time spent building traces";
    TRACE_COUNT: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_COUNT", "Collect trace-entry and iteration counts";
    TRACE_NOTHREADED: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOTHREADED", "Skip enabling threaded interpreter back-edge hooks on VM entry";
    TRACE_THREADED: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_THREADED", "Force the threaded interpreter when tracing";
    TRACE_NOSINK: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOSINK", "Disable trace allocation sinking";
    TRACE_NOREDUNDANT: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOREDUNDANT", "Disable trace redundant load elimination";
    TRACE_NOHOISTG: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOHOISTG", "Disable trace guard hoisting";
    CODEGEN_EAGER: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Tuning, "LUAU_CODEGEN_EAGER", "Compile all nested functions eagerly";
    CODEGEN_NOLIVE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_CODEGEN_NOLIVE", "Disable method JIT liveness information";
    DBG_CARRY: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_DBG_CARRY", "Print method JIT register carry plans";
    CODEGEN_STATS: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_CODEGEN_STATS", "Print method JIT compilation statistics";
    CODEGEN: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Tuning, "LUAU_CODEGEN", "Request native code for each chunk";
    CODEGEN_DISABLED: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Zero),
        Tuning, "LUAU_CODEGEN", "Force the interpreter at CLI startup";
    TYPEINFO_DISABLED: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Zero),
        Debug, "LUAU_TYPEINFO", "Suppress bytecode type information";
    COMPILE_TIME: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_COMPILE_TIME", "Report bytecode compilation time";
    TRACE_ADDR: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_ADDR", "Print native trace address ranges";
    TRACE_BODYDBG: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_BODYDBG", "Print body re-entry diagnostics";
    TRACE_BRSELECT: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_BRSELECT", "Use branches for selects";
    TRACE_CYCLES: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_CYCLES", "Use cycle-based trace heuristics";
    TRACE_DUMP_RAW: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_DUMP_RAW", "Dump traces with raw recording identifiers";
    TRACE_FBDBG: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_FBDBG", "Print trace fallback diagnostics";
    TRACE_HOMES: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_HOMES", "Print register homes";
    TRACE_INHDBG: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_INHDBG", "Print register inheritance diagnostics";
    TRACE_METAMEM: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_METAMEM", "Include metatable operations in trace memory analysis";
    TRACE_NOABC: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOABC", "Disable array bounds check elimination";
    TRACE_NOAMISS: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOAMISS", "Disable array-miss specialization";
    TRACE_NOAREFFUSE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOAREFFUSE", "Disable array reference fusion";
    TRACE_NOASSERT: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOASSERT", "Disable assert inlining";
    TRACE_NOAVX: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOAVX", "Disable AVX code generation";
    TRACE_NOBODY: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOBODY", "Disable body re-entry";
    TRACE_NOCHAIN: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOCHAIN", "Disable side trace chaining";
    TRACE_NODOWNREC: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NODOWNREC", "Disable down-recursion recording";
    TRACE_NOFASTRET: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOFASTRET", "Disable fast trace returns";
    TRACE_NOHMISSHOIST: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOHMISSHOIST", "Disable hash-miss hoisting";
    TRACE_NOHNEXTINLINE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOHNEXTINLINE", "Disable hash iteration inlining";
    TRACE_NOHPAIRS: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOHPAIRS", "Disable recording hash iteration";
    TRACE_NOICTL: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOICTL", "Disable integer loop control";
    TRACE_NOIFCONV: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOIFCONV", "Disable if-conversion";
    TRACE_NOINHERIT: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOINHERIT", "Disable inherited register layouts";
    TRACE_NOINLINECACHE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOINLINECACHE", "Disable inline caches";
    TRACE_NOINLINELOOPS: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOINLINELOOPS", "Disallow loops in inlined calls";
    TRACE_NOINNERFIRST: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOINNERFIRST", "Disable recording inner loops first";
    TRACE_NOINSERTINLINE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOINSERTINLINE", "Disable table.insert inlining";
    TRACE_NOINTIND: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOINTIND", "Disable integer induction variables";
    TRACE_NOKNOWN: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOKNOWN", "Disable known-value tracking";
    TRACE_NOLASTITER: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOLASTITER", "Disable last-iteration recording shortcuts";
    TRACE_NOLEAFTOSTRING: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOLEAFTOSTRING", "Disable tostring leaf calls";
    TRACE_NOMEMKEYS: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOMEMKEYS", "Disable keyed memory analysis";
    TRACE_NOMODPHI: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOMODPHI", "Disable modular phi narrowing";
    TRACE_NOPRUNE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOPRUNE", "Disable trace snapshot pruning";
    TRACE_NORANDOM: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NORANDOM", "Disable math.random inlining";
    TRACE_NORECINLINE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NORECINLINE", "Disable recursive call inlining";
    TRACE_NOREGENTRY: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOREGENTRY", "Disable register entry";
    TRACE_NOSHAREDEXIT: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOSHAREDEXIT", "Disable shared exit stubs";
    TRACE_KEEPBUILTINS: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_KEEPBUILTINS", "Trace loops that call bit32/integer/buffer/vector builtins (as calls) instead of leaving them to the method JIT";
    TRACE_GCEXIT: BoolFlag / Bool = BoolFlag::new(false, EnvBool::One),
        Debug, "LUAU_TRACE_GCEXIT", "Stress: traces that allocate take their GC exit at every back edge";
    TRACE_NOSIDE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOSIDE", "Disable side tracing";
    TRACE_NOSTRBYTE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOSTRBYTE", "Disable string.byte inlining";
    TRACE_NOSTRGET: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOSTRGET", "Disable string key lookup specialization";
    TRACE_NOSTRMAP: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOSTRMAP", "Disable string mapping specialization";
    TRACE_NOSTRSUB: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOSTRSUB", "Disable string.sub inlining";
    TRACE_NOTAGELIDE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOTAGELIDE", "Disable tag elision";
    TRACE_NOTAGRUN: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOTAGRUN", "Disable tag-run restoration";
    TRACE_NOTAKEOVER: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOTAKEOVER", "Disable side trace takeover";
    TRACE_NOTLENFAST: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOTLENFAST", "Disable the table length fast path";
    TRACE_NOTOSTR: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_NOTOSTR", "Disable numeric tostring inlining";
    TRACE_PASSTIME: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_PASSTIME", "Report optimizer pass timing";
    TRACE_PRUNESINK: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_PRUNESINK", "Allow snapshot pruning for traces with sunk allocations";
    TRACE_ROUNDS: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_ROUNDS", "Report optimizer rounds";
    TRACE_SIDES64: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_SIDES64", "Use the reduced side trace cap";
    TRACE_STACKCHK: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_STACKCHK", "Force stack checks";
    TRACE_STORMDBG: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_STORMDBG", "Print exit storm diagnostics";
    TRACE_VALIDATE: BoolFlag / Bool = BoolFlag::new(false, EnvBool::Present),
        Debug, "LUAU_TRACE_VALIDATE", "Validate IR after optimizer passes";
    TRACE_DUMP: TextFlag / Text = TextFlag::new(),
        Debug, "LUAU_TRACE_DUMP", "Directory for trace IR dumps";
    TRACE_ASM: TextFlag / Text = TextFlag::new(),
        Debug, "LUAU_TRACE_ASM", "Directory for trace machine code dumps";
    CODEGEN_DUMP: TextFlag / Text = TextFlag::new(),
        Debug, "LUAU_CODEGEN_DUMP", "File for the method JIT listing";
    CODEGEN_BIN: TextFlag / Text = TextFlag::new(),
        Debug, "LUAU_CODEGEN_BIN", "Directory for method JIT machine code dumps";
    CODEGEN_RANGE: TextFlag / Text = TextFlag::new(),
        Debug, "LUAU_CODEGEN_RANGE", "Compile only methods in the specified lo:hi sequence range";
}

/// Capture legacy environment aliases once, before explicit settings.
pub fn initialize() {
    static INIT: Once = Once::new();
    INIT.call_once(|| {
        for flag in FLAGS {
            if !flag.alias.is_empty() {
                if let Some(value) = std::env::var_os(flag.alias) {
                    flag.read_env(value);
                }
            }
        }
    });
}

fn lookup(name: &str) -> Option<&'static Flag> {
    let name = match name {
        "DebugLuauUserDefinedClassesRuntime" => "DebugLuauUserDefinedClasses",
        _ => name,
    };
    FLAGS
        .iter()
        .find(|f| f.name == name || (!f.alias.is_empty() && f.alias == name))
}

/// Set a process-wide flag before creating a state. Explicit values override
/// environment aliases. Booleans accept `true`/`false` or `1`/`0`.
pub fn set_fflag(name: &str, value: &str) -> Result<(), String> {
    initialize();
    lookup(name)
        .ok_or_else(|| format!("unknown fast flag {name}"))?
        .set(value)
        .map_err(|error| format!("{name}: {error}"))
}

/// Apply a comma-separated CLI list. Unimplemented C++ flags are ignored for
/// compatibility with scripts that pass the same list to both CLIs.
pub fn set_cli_flags(flags: &str) -> Result<(), String> {
    initialize();
    for item in flags.split(',') {
        if let Some((name, value)) = item.split_once('=') {
            if let Some(flag) = lookup(name) {
                flag.set(value)
                    .map_err(|error| format!("{name}: {error}"))?;
            }
        } else if lookup(item).is_some() {
            return Err(format!("{item}: expected name=value"));
        }
    }
    Ok(())
}

pub fn print_list() {
    for flag in FLAGS {
        println!(
            "{} [{}] default={}  {}",
            flag.name,
            flag.class,
            flag.default_value(),
            flag.description
        );
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn preserves_legacy_boolean_alias_semantics() {
        for (mode, input, expected) in [
            (EnvBool::Present, "0", true),
            (EnvBool::Nonzero, "0", false),
            (EnvBool::Nonzero, "", true),
            (EnvBool::One, "1", true),
            (EnvBool::One, "yes", false),
            (EnvBool::Zero, "0", true),
        ] {
            let flag = BoolFlag::new(false, mode);
            flag.read_env(input.into());
            assert_eq!(flag.get(), expected);
        }
    }

    #[test]
    fn rejects_integers_outside_the_supported_range() {
        let flag = IntFlag::new(3, 0, 6);
        assert!(flag.set("-1").is_err());
        assert!(flag.set("7").is_err());
        assert_eq!(flag.get(), 3);
        assert!(flag.set("4").is_ok());
        assert_eq!(flag.get(), 4);
    }

    #[test]
    fn text_overrides_take_effect_before_first_use() {
        let flag = TextFlag::new();
        flag.set("environment".into()).unwrap();
        flag.set("explicit".into()).unwrap();
        assert_eq!(flag.get(), Some(OsStr::new("explicit")));
        assert!(flag.set("late".into()).is_err());
    }
}
