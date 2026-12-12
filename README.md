<p align="center">
  <img src="assets/icon.png" alt="luaurs" width="200">
</p>

<h1 align="center">luaurs</h1>

<p align="center">
  <a href="https://luau.org">Luau</a>, rewritten from scratch in Rust, JIT included.
</p>

<p align="center">
  <b><a href="https://spjreach.github.io/luaurs/">Documentation</a></b>: getting started, embedding, the JITs, and every library function.
</p>

---

luaurs started as a fun experiment: could the whole Luau toolchain (parser, compiler, VM and
JIT) be written in Rust and come out *faster* than the original C++? It turns out it can.

What you get:

- **The full language.** It passes all 59 of Luau's own conformance tests, with the JIT on and
  with it off, and the compiler produces byte-for-byte the same bytecode as the C++ one.
- **Speed.** On Luau's benchmark suite, the luaurs JIT beats the official C++ JIT on
  **164 of 217 benchmarks**, is within 3% on 184 of them, and is about **23% faster overall**
  (numbers below).
- **A Rust library.** Drop it into your Rust project, run Luau code and pass values back and
  forth in a few lines.
- **Some extras for game-style scripts.** A `task` scheduler, `Signal` objects, a `Regex`
  library and a few more `debug` helpers, in the style of Roblox's APIs.

## Benchmarks

All numbers are from Luau's own benchmark suite (`bench/`), comparing the luaurs JIT against
the C++ Luau JIT (`luau --codegen`). Each benchmark ran 3 times on the same Windows x64 machine
and the best time of each counts. "Speed vs C++" above 1 means luaurs is faster (bold when
it's at least 3% faster).

Over all 217 benchmarks that report a time (the ones below plus the micro, GC and "vibemark" sets):

| | |
|---|---|
| luaurs faster | 164 of 217 (184 within 3%) |
| Overall (geometric mean of time) | luaurs takes **0.77×** the time of C++ |
| Best case | `sha3_int64`: about 5× faster |
| Worst case | proxy arithmetic: about 1.3× slower; `air`, `pcall` with yield: about 15% slower |

<details>
<summary><b>The main benchmark set, one by one</b></summary>

| Benchmark | C++ Luau JIT (ms) | luaurs JIT (ms) | Speed vs C++ |
|---|--:|--:|--:|
| base64 | 10.81 | 8.86 | **1.22×** |
| chess | 49.48 | 51.78 | 0.96× |
| integers/blake2b_bit32 | 14.17 | 10.05 | **1.41×** |
| integers/blake2b_int64 | 0.82 | 0.63 | **1.30×** |
| integers/murmur128_bit32 | 45.33 | 33.49 | **1.35×** |
| integers/murmur128_int64 | 0.82 | 0.59 | **1.40×** |
| integers/pollard_rho_bit32 | 90.30 | 34.81 | **2.59×** |
| integers/pollard_rho_int64 | 1.61 | 1.48 | **1.09×** |
| integers/sha3_bit32 | 20.60 | 11.43 | **1.80×** |
| integers/sha3_int64 | 4.12 | 0.85 | **4.84×** |
| integers/sha512_bit32 | 4.05 | 3.83 | **1.06×** |
| integers/sha512_int64 | 3.01 | 1.34 | **2.24×** |
| integers/xxh64_bit32 | 49.75 | 39.16 | **1.27×** |
| integers/xxh64_int64 | 1.91 | 0.75 | **2.53×** |
| life | 21.20 | 23.05 | 0.92× |
| matrixmult | 7.35 | 4.63 | **1.59×** |
| mesh-normal-scalar | 15.35 | 12.05 | **1.27×** |
| mesh-normal-vector | 6.05 | 5.50 | **1.10×** |
| pcmmix | 0.53 | 0.57 | 0.91× |
| qsort | 41.19 | 40.14 | 1.03× |
| sha256 | 5.99 | 2.70 | **2.22×** |
| shootout/ack | 27.63 | 26.39 | **1.05×** |
| shootout/binary-trees | 16.40 | 12.02 | **1.36×** |
| shootout/fannkuch-redux | 4.50 | 3.99 | **1.13×** |
| shootout/fixpoint-fact | 36.66 | 39.14 | 0.94× |
| shootout/heapsort | 10.97 | 8.30 | **1.32×** |
| shootout/mandel | 36.72 | 39.46 | 0.93× |
| shootout/n-body | 8.05 | 7.46 | **1.08×** |
| shootout/n-body-vector | 4.79 | 4.92 | 0.97× |
| shootout/qt | 29.38 | 22.42 | **1.31×** |
| shootout/queen | 0.74 | 0.55 | **1.35×** |
| shootout/scimark | 21.00 | 18.24 | **1.15×** |
| shootout/spectral-norm | 11.11 | 4.55 | **2.44×** |
| sieve | 107.39 | 108.01 | 0.99× |
| sunspider/3d-cube | 3.19 | 2.97 | **1.07×** |
| sunspider/3d-morph | 11.92 | 2.50 | **4.77×** |
| sunspider/3d-raytrace | 3.57 | 2.70 | **1.32×** |
| sunspider/controlflow-recursive | 2.88 | 1.96 | **1.47×** |
| sunspider/crypto-aes | 5.60 | 5.61 | 1.00× |
| sunspider/fannkuch | 6.70 | 5.92 | **1.13×** |
| sunspider/math-cordic | 4.38 | 3.07 | **1.43×** |
| sunspider/math-partial-sums | 6.36 | 2.96 | **2.15×** |
| sunspider/n-body-oop | 10.47 | 10.96 | 0.96× |
| tictactoe | 63.49 | 59.96 | **1.06×** |
| trig | 23.58 | 5.61 | **4.20×** |
| vector-math | 2.64 | 1.84 | **1.43×** |
</details>

Your numbers will differ with your CPU, so run them yourself (see
[Building and testing](#building-and-testing)). Differences of a few percent are within the
noise between runs.

## Tracing JIT (experimental)

There's a second JIT in the works, built the way LuaJIT's is: instead of compiling whole functions,
it watches which loops get hot, records one trip around the loop (following calls into other
functions), and compiles exactly that path into tight machine code with values kept in CPU
registers. If something unexpected happens (a type changes, a branch goes the other way) it hops
back to the regular JIT mid-loop, and branches that keep going the other way get their own
compiled "side traces".

It's off by default. Turn it on with an environment variable:

```sh
LUAU_TRACE=1 luau script.luau
```

Everything outside the traced loops still runs on the regular JIT, so it never makes a program
much slower; on loop-heavy code it can make it a lot faster. On the classic shootout programs
(Windows x64, milliseconds as each program times itself, median of 7 runs, lower is better;
measured 2026-12-06):

| Benchmark | luaurs + tracing | C++ Luau (JIT) | LuaJIT 2.1 |
|---|---:|---:|---:|
| mandel | **9.0** | 150.0 | 30.7 |
| spectral-norm | **1.9** | 37.3 | 2.0 |
| n-body | **3.1** | 8.5 | 3.3 |
| heapsort | **16.7** | 39.8 | 22.0 |
| fannkuch-redux | **23.1** | 48.5 | 23.3 |
| binary-trees | **57.9** | 91.8 | 59.7 |

It beats C++ Luau and LuaJIT on all of them: LuaJIT by 3x on mandel (allocation sinking removes
all of its complex-number tables), by about 25% on heapsort, and by a few percent on the rest.

Traces handle calls (inlined, vararg functions included), recursion (function traces), upvalues,
closures (also capturing locals by reference), table creation and fields, arrays and appends, `#t`,
`pairs`/`ipairs`, vectors, string and math builtins, any C function - including ones that call back
into Lua like `pcall`, `table.sort` with a comparator or `string.gsub` with a function, and yields
through them inside coroutines - arithmetic and comparison metamethods, and loops inside loops.
`LUAU_TRACE_LOG=1` (or `=2` for reasons) prints what it compiled and why it gave up,
`LUAU_TRACE_TIME=1` how long building traces took; `luaurs_jit.status()` / `luaurs_jit.flush()` / `luaurs_jit.off()`
work from scripts.

## Using it from the command line

```sh
cargo build --release
./target/release/luau script.luau            # run a script (JIT on; --no-codegen for the interpreter)
./target/release/luau                        # interactive REPL
./target/release/luau-compile --text a.luau  # see the bytecode
```

It takes the same flags as the C++ `luau` tool: `-O0..2`, `-g0..2`, `--codegen`,
`--no-codegen`, `--profile`, `--coverage`, `-a` for script arguments, and so on.

### Fast flags

Use `luau --fflags-list` to see the registered flags and
`--fflags=Name=value,OtherName=value` to set them. The
[FFlags reference](docs/fflags.html) covers defaults, legacy environment aliases
and configuration through the Rust embedding API.

## Using it from Rust

**Toolchain note:** this crate currently requires nightly Rust because `luau-rt` uses the
unstable `explicit_tail_calls` feature. `.cargo/config.toml` sets `RUSTC_BOOTSTRAP=1` only
for builds inside this repository; that setting does not apply to downstream projects. A
consumer can build with nightly, or explicitly set `RUSTC_BOOTSTRAP=1` in their own build
environment (not recommended as a stable-Rust compatibility guarantee).

Add it to your `Cargo.toml`:

```toml
[dependencies]
luaurs = { git = "https://github.com/spjreach/luaurs" }
```

Then:

```rust
use luaurs::{Function, Luau, Value};

fn main() -> Result<(), luaurs::Error> {
    let lua = Luau::new();

    // run some code
    lua.load(r#"print("hello from " .. _VERSION)"#).exec()?;

    // get a value back
    let answer: f64 = lua.load("return 6 * 7").eval()?;

    // let Luau call a Rust function
    let shout = lua.create_function(|_, args| {
        let s = args.first().and_then(Value::as_str).unwrap_or("").to_uppercase();
        Ok(vec![Value::from(s)])
    });
    lua.globals().set("shout", shout)?;

    // hand Luau a table
    let config = lua.create_table();
    config.set("width", 1280)?;
    lua.globals().set("config", config)?;

    // call a Luau function from Rust
    let fib: Function = lua
        .load("local function fib(n) return n < 2 and n or fib(n-1) + fib(n-2) end return fib")
        .eval()?;
    let fib30: f64 = fib.call_get((30,))?;

    println!("{answer} {fib30}");
    Ok(())
}
```

Runnable versions are in `crates/luaurs/examples/`:

```sh
cargo run -p luaurs --example hello     # the tour above
cargo run -p luaurs --example compiled  # bytecode, errors, Rust functions
cargo run -p luaurs --example regex     # the Regex library from Rust and Luau
```

### Compiling once and handling errors

`lua.compile` returns bytecode that can be loaded and run as often as you like, with the
usual `Chunk` arguments:

```rust
let bytecode = lua.compile("local a, b = ... return a * b + 1")?;
let results = lua.load(&bytecode).bytecode().call((6, 7))?;
let answer = results.first().and_then(Value::as_number).unwrap_or(0.0);
assert_eq!(answer, 43.0);
```

Runtime errors carry the chunk name and line, and compile errors are returned before any
script runs:

```rust
match lua.load("return missing.value").name("demo").exec() {
    Ok(()) => {}
    Err(error) => eprintln!("runtime: {error}"),
}

if let Err(error) = lua.compile("local = 1") {
    eprintln!("compile: {error}");
}
```

The `task`, `Signal` and `Regex` extras are installed by default, so scripts loaded through
this crate can use them exactly like the CLI does. See the `regex` example for using the
regex engine directly from Rust as well.

### The API in short

| | |
|---|---|
| `Luau::new()` / `Luau::with_options(Options { .. })` | create a state; options turn the JIT, sandboxing and the extra libraries on or off and set `-O`/`-g` levels |
| `lua.load(src)` | gives a `Chunk`: `.name("x")`, `.exec()`, `.eval::<T>()`, `.call(args)`, `.into_function()`, `.bytecode()` |
| `lua.compile(src)` | compile to bytecode (`Vec<u8>`); load it later with `lua.load(bc).bytecode()` |
| `lua.globals()`, `set_global`, `get_global` | the global table |
| `Table` | `get`, `set` (metamethods apply), `raw_get`, `raw_set`, `len`, `pairs`, `sequence` |
| `Function` | `call(args) -> Vec<Value>`, `call_get::<T>(args)` |
| `lua.create_function(\|lua, args\| ...)` | wrap a Rust closure; returning `Err` raises a Luau error |
| `Value` | `Nil`, `Boolean`, `Number`, `Integer`, `Vector`, `String`, `Table`, `Function`, `Other` |
| `lua.run_scheduler()` | run whatever `task.defer` / `task.delay` / `task.wait` left pending |

Arguments can be `()`, tuples of up to three values, or a `Vec<Value>`. Results convert to
`f64`, `i64`, `bool`, `String`, `Table`, `Function`, `Value` or `Option<T>`.

Need to go lower? `luaurs::luau_rt` is the VM with the classic C-style API (`lua_pushnumber`,
`lua_pcall`, ...) and `luaurs::luau_compiler` is the compiler.

## The extras

These aren't part of standard Luau. The CLI always loads them; in the library they're on by
default and `Options::task_library` turns them off.

**`task`**: `spawn(f | thread, ...)`, `defer(...)`, `delay(seconds, ...)`,
`wait(seconds?)` (returns the time waited), `cancel(thread)`, and `desynchronize()` /
`synchronize()`, which do nothing here. If a scheduled thread errors, you get its stack trace
and the rest of the script keeps going.

**`Signal`**: `Signal.new()` gives you an object with `:Connect(fn)`, `:Once(fn)`, `:Wait()`,
`:Fire(...)` and `:DisconnectAll()`. A connection has `:Disconnect()` and `.Connected`, and
`typeof(signal)` is `"Signal"`.

```lua
local done = Signal.new()
task.delay(1, function() done:Fire("ready") end)
print(done:Wait())  --> ready
```

**`Regex`**: a regular-expression engine. Patterns are compiled to a Thompson NFA and run by
a Pike VM, so matching is linear in the size of the input (there is no catastrophic
backtracking). A literal prefix and a first-character class skip regions that cannot start a
match.

`Regex.new(pattern [, flags])` returns a `Regex` object. `flags` is a string made of `i`
(case-insensitive), `m` (multi-line `^`/`$`), `s` (`.` matches a newline) and `x` (ignore
whitespace and `#` comments). Inline flags (`(?i)`, `(?im-sx:...)`) work too.
`Regex.Escape(text)` escapes a string so it can be used literally in a pattern.

| | |
|---|---|
| `re:Match(contents) -> match?` | first match, or `nil` |
| `re:MatchMany(contents [, limit]) -> {match}` | every non-overlapping match |
| `re:Find(contents [, init]) -> match?` | first match at or after the 1-based `init` |
| `re:Test(contents)`, `re:IsMatch(contents)` | `true` when the pattern matches |
| `re:Replace(contents, replacement) -> string` | replace the first match |
| `re:ReplaceAll(contents, replacement) -> string` | replace every match |
| `re:Split(contents [, limit]) -> {string}` | split on matches |
| `re:Count(contents) -> number` | number of matches |
| `re.Pattern`, `re.Flags`, `re.GroupCount`, `re.GroupNames` | pattern information |
| `re:GetPattern()` | the pattern |

A `match` has `.Text` (also `.Value`), `.Start`/`.Finish` (1-based, inclusive, like
`string.find`), `.ByteStart`/`.ByteEnd` (0-based, end exclusive), `.Captures[0..n]`,
`.Starts[0..n]` and `.Ends[0..n]`, plus `:GetCapture(i)`, `:GetStart(i)`, `:GetEnd(i)` and
`:GetText()`. Capture 0 is the whole match. `tostring(match)` returns its text.

`replacement` uses `$0` (whole match), `$1`..`$99`, `${name}` and `$name` for named groups,
and `$$` for a literal `$`. It can also be a function that receives the match and returns
the string to insert. `Replace` also accepts a match object as `contents`.

```lua
local input = "[DEBUG] (ID): 99821"
local label = "[DEBUG] (ID): "

local escaped = Regex.Escape(label)
local regex = Regex.new(escaped .. "(\\d+)")
local match = regex:Match(input)

if match then
    print("ID:", regex:Replace(match, "$1"))  --> ID: 99821
end
```

Supported syntax: literals, `.`, `^`, `$`, `\A`, `\z`, `\Z`, `\b`, `\B`, character classes
(`[...]`, `[^...]`, POSIX `[[:alpha:]]`), escapes (`\n`, `\t`, `\xHH`, `\u{...}`,
`\Q...\E`), `\d \D \w \W \s \S`, Unicode properties (`\p{L}`, `\p{Lu}`, ...), groups
(capturing, `(?:...)`, named `(?<name>...)` / `(?P<name>...)`), alternation and greedy/lazy
quantifiers (`* + ? {n} {n,} {n,m}`). Backreferences and lookaround raise an error instead of
silently doing the wrong thing.

```lua
local regex = Regex.new("(?<word>[A-Za-z]+):(\\d+)")
local m = regex:Match("My Cool Id: 31235335")
if m then
    print(m.Captures[1])                             --> Id
    print(regex:Replace(m, "$2"))                    --> 31235335
    print(regex:ReplaceAll("a:1 b:2", "${word}=$2")) --> a=1 b=2
end
```

**`debug`**: on top of the usual `info` and `traceback`, there are:
- `newcclosure(f, name?)` and `newlclosure(f, name?)`;
- `setreadonly(t, bool)`;
- `getupvalue`, `setupvalue`, `getlocal`, `setlocal`, `getmetatable`, `setmetatable` and
  `getregistry`.

## How it's organized

| Crate | What's in it |
|---|---|
| `crates/luau-common` | bytecode format, opcodes, builtin ids, hashing, allocator |
| `crates/luau-ast` | lexer and parser |
| `crates/luau-compiler` | the bytecode compiler (constant folding, inlining, loop unrolling, type info) |
| `crates/luau-rt` | VM, garbage collector, coroutines, standard libraries, `task`/`Signal`/`Regex`, and the x64 JIT (`codegen/`) |
| `crates/luau-config`, `crates/luau-require` | `.luaurc` / `.config.luau` and require-by-string |
| `crates/luaurs` | the Rust library |
| `crates/luau` | the `luau` and `luau-compile` programs |

The JIT turns bytecode straight into x64 machine code, keeping track of each register's type and
where it lives as it goes. Most of its speed comes from three tricks:
- it spots repeated calculations and reuses the result;
- it keeps loop variables in CPU registers between iterations instead of writing them back to
  memory;
- when a guess about a type turns out wrong, it recompiles the function using what it saw.

## Building and testing

Building the workspace currently requires nightly Rust because `luau-rt` uses the unstable
`explicit_tail_calls` feature. The repository's `.cargo/config.toml` enables `RUSTC_BOOTSTRAP`
for local builds, but this configuration does not travel with crates.io or git dependencies.
Downstream users should use nightly; setting `RUSTC_BOOTSTRAP=1` themselves is a workaround,
not a stable-Rust compatibility guarantee.

```sh
cargo build --release
cargo test --release      # unit and library tests
bash sweep.sh             # Luau's conformance tests with the JIT (LUAU_CODEGEN=0 bash sweep.sh for the interpreter)
bash tools/jitdiff.sh     # tests/jit: the JIT must print exactly what the interpreter prints
```

To compare against C++ Luau yourself, build it with its JIT enabled, point `LUAU_REF` at its
`luau.exe`, and run `bash tools/benchrep.sh .`.

## Roadmap

The goal hasn't changed since day one: **be faster than C++ Luau everywhere**, not just on
average. Right now luaurs wins 164 of 217 benchmarks; the rest are the to-do list.

| Priority | Improvement | Status |
|---|---|---|
| High | Close the remaining benchmark gaps: metatable arithmetic (table and proxy `__add` etc., 1.1–1.3×), `air` (about 14%), `life`, `pcmmix` (about 9%), `table.find` loops | In progress. Done so far: `murmur128_int64` (now 1.4× faster than C++), proxy `__index` (about 1.7× faster), loop values kept in registers (`matrixmult` 1.6×, `scimark` 1.15× faster), `table.find` over numbers with SSE2 |
| High | Tracing JIT (LuaJIT-style, `LUAU_TRACE=1`): beat LuaJIT | Ahead of LuaJIT on all six shootout programs (see above); next is cheaper trace building (warm-up), then turning it on by default |
| High | Keep integer (`int64`) loop variables in CPU registers across iterations | Planned (numbers and vectors already are) |
| High | Expand JIT support beyond x64 Windows and Linux | Linux x64 done (both JITs, tested under WSL); macOS x64/arm64 not started (no hardware to test on) |
| High | More JIT/interpreter differential tests | Done: every opcode a script can produce is covered (the rest need host userdata types, a debugger or native code); a random-program fuzzer against C++ Luau runs in the suite |
| High | Improve JIT deoptimization and fallback coverage | Ongoing (type-change and metamethod bail tests added) |
| Medium | Type checker integration | Planned |
| Medium | More detailed JIT profiling tools | Planned |
| Medium | Public API documentation and examples | Largely done: examples in `crates/luaurs/examples/`, userdata, tracebacks, `Vec`/`HashMap` conversions |
| Medium | Publish the crates on crates.io | In progress |

## Current limits

- The JITs run on **x64 Windows and x64 Linux** (tested with glibc). Elsewhere (macOS, arm64) your code runs in the interpreter.
- Luau's type checker, linter and autocomplete aren't ported. Type annotations still parse and
  compile fine, they just aren't checked.
- Of the syntax errors in a file, you get the first one, the same one the C++ parser reports.

## License

MIT; see [LICENSE](LICENSE). luaurs is a port of [Luau](https://github.com/luau-lang/luau)
by Roblox (MIT), which itself comes from [Lua 5.1](https://www.lua.org) by Lua.org, PUC-Rio
(MIT). The conformance tests in `tests/conformance` and the benchmarks in `bench` come from the
Luau repository (see `tests/LUAU_LICENSE.txt`).
