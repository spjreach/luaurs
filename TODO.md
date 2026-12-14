# luaurs: what's left

The goal: be **faster than both C++ Luau and LuaJIT everywhere**, with results identical to C++ Luau, then ship it.

**Identical results, not an identical implementation** (owner decision, 2026-12-13). What a script computes must match C++: output, errors and messages, bytecode, and library semantics. *How* we get there doesn't have to match. Matching C++'s speed is not the target; beating it is. Where an area runs only at C++ speed (strings today), it counts as open work, not as done. So, wherever it makes us faster:

- Data structures, algorithms and memory layout may differ from C++: the string table, the allocator, table internals, GC design.
- Things a script can only see as numbers may differ: GC pacing, heap size, `collectgarbage("count")`, the shrink and grow thresholds, and when collections happen.
- C++'s design is the baseline to beat, not the spec. "C++ does it this way" is no reason to keep something slow.
- Still identical: the results above, plus anything a test or the bytecode check compares.

Last updated 2026-12-12. Round 5: sol works from `prompt-for-sol-5.md` (FFlags docs, exit stubs, pcall paths, air/pcmmix, binary-trees first run, `task.all`/`race`); Claude does the section-9 syntax and the optimizer. Round 4 (below) is meant to close everything that is left; items marked **[you]** are decisions for the project owner.

**Owners:** **[sol]** means assigned to sol (GPT-6.2-sol), **[claude]** Claude, **[open]** nobody yet. Both commit directly to `main` (rebase, full suite green on what is pushed, never force-push) and mark their tasks done here.

## Done since the last version of this list

Sol's round 2, reviewed, tested and merged by Claude:

- **`sol/spectral-loop`** (`eb015ae`): spectral-norm's inner loop. `L->global` stays in a free callee-saved register for the back-edge interrupt check (the check itself stays), a guarded array load uses `[base + index*8]` directly, and AVX int-to-double conversions take a live constant's register as the upper lane. Review: the prologue saves every callee-saved register, the register is reloaded at every way back into the loop (side-trace re-entry and body entry), and the scaled `lea` keeps the 32-bit zero-extension.
- **`sol/side-trace-entry`** (`aeef49e`): a side trace reuses its parent's registers for loop-invariant numbers and the array base/size. Side-trace doubles come from RIP-relative literals. Review: values are offered only at call-free exits of call-free parents that store only to existing array elements, for table slots no snapshot writes, and only to the side trace's call-free entry prefix.
- **`sol/gc-first-run`** (`abcd96f`): the mark phase has a fast path for strong array-only tables. Review: same visit order, and the same work charge as `table_cost`. The skipped dummy-node `removeentry` is a no-op (its key is nil). Sol's page-batching experiments showed no gain and were reverted on the branch.
  - Claude kept the `propagatemark` fast path but dropped the branch inlined into `markvalue`: it cost mandel ~3% (method JIT, 21 pairs) for no gain of its own. Against main: binary-trees 0.96 (method JIT) and 0.97 (traced).
- **`sol/deterministic-traces`** (`ee5125c`, sol forgot to push it; Claude pushed it after review): `rdtsc` timing is now opt-in (`LUAU_TRACE_CYCLES=1`). By default only consecutive root-entry failures count as a storm, and a storm on a trace of 1024+ instructions stops re-recording that loop. Trace dumps are named by entry and parent exit, so runs can be compared (`LUAU_TRACE_DUMP_RAW=1` keeps the old per-recording ids).
  - **It includes the fix for the flaky Mandelbrot crash** (`469e761`): a linked trace could change the active frame before the exit handler read it. `tc/mand.lua` and `tc/mand6.lua` with `LUAU_TRACE_SHORTTRIP=0 LUAU_TRACE=1 LUAU_TRACE_HOTLOOP=2`: 80 of 80 runs matched C++ (it used to crash about 1 run in 15).
- **`sol/tools-in-repo`** (`f87e470`): the suite (`tools/big_nobench.sh`), `bccheck.sh`, `ab.sh`, `safe_run.ps1`, `winprof.py`, the `tools/tc/` trace corpus and the benchmark variants (`tools/benchmarks/`) are in the repo. `LUAU_REF` and `LUAJIT` set the reference executables. See `tools/README.md`.

Claude:

- **Fixed the hang with tracing on the plain interpreter** (`--no-codegen` + `LUAU_TRACE=1`, `tc/accum.lua`). When a trace's integer-narrowed version fails to compile (here: `7 - (i - x)`, an I64 op with a constant first operand), its fallback version is installed. The fallback never got the trace's root key, so every exit resumed at pc 0 and ran the function again from its start, forever. It also lost `no_int` (so it could narrow integers that a failed entry check had turned off) and a linked trace's link cell. Regression test: `tests/trace/trace_fallback_resume.lua`.
- **Stress modes are in the suite**: `STRESS=1` in `tools/jitdiff.sh` also runs tracing on the plain interpreter and `LUAU_TRACE_SHORTTRIP=0`. `big_nobench.sh` runs both at hot-loop 56 and 2, over `tests/jit`, `tests/trace` and `tools/tc`.
- **Differential tests: every opcode a script can produce is covered.** New tests: `jit_op_loadkx_jumpx.lua` (13,232 `LOADKX`, 3 `JUMPX`, from a generated function) and `jit_op_coverage.lua` (`COVERAGE`, run with `--coverage`). The rest of the 96 can't come from a script: `GETUDATAKS`, `SETUDATAKS` and `NAMECALLUDATA` need host userdata type info, `NATIVECALL` is set up by native code at run time, `BREAK` comes from debugger breakpoints, `CMPPROTO` and `NOP` aren't emitted by the compiler, and `COUNT` isn't an opcode.
- **`--coverage` now writes `coverage.out`** (lcov, as C++ Luau's CLI does) and prints the same `Coverage dump written to ...` line. Before, the flag compiled with coverage but never wrote anything. The file is byte-identical to C++'s.
- **Fixed: the tracing JIT skipped coverage counts.** The recorder treated `COVERAGE` as a no-op, so lines inside a trace stopped counting hits. Code compiled with coverage now isn't traced: the interpreter and the method JIT count every hit. `tools/jitdiff.sh` now compares `coverage.out` between modes too.
- **The backend compiles I64 ops with a constant first operand** (`k - y`). Loops like `x = 7 - (i - x)` used to fall back to doubles; they now stay on integers and run ~27% faster.
- **No slowdown against main** (interleaved medians, 15 pairs). Method JIT: all six within ±1.1%, binary-trees 0.96. Tracing: mandel 0.67, fannkuch-redux 0.96, spectral-norm 0.96, binary-trees 0.97, heapsort 0.99, n-body 1.00.
- README and the crate README: fresh tracing-JIT table (three-way, below), and the opcode-coverage roadmap row.
- Saved sol's uncommitted Dec 2 experiments as local commits so nothing is lost: `sol/wip-gc-mark`, `sol/wip-table-append`, `sol/wip-table-iteration`, `sol/wip-trace-optimize-speed`, `sol/wip-spectral-dec2`. None are reviewed; the TODO already records these attempts as showing no gain.

## Round 3 (merged into `main` at `4863732`, full suite green)

- [x] Method JIT keeps tables, integers and the numeric-for index (as an exact u32) in registers across iterations (`8d0b082`/`33a40fa`). Against the previous build: scimark 0.81, matrixmult 0.87, n-body 0.92, blake2b_bit32 0.83, fannkuch 0.95; broad set (51 benchmarks) neutral elsewhere. Tests: `jit_carry_gp.lua`, `jit_carry_index.lua`. This is the "int64 loop variables in registers" item.
- [x] `--coverage` tracks required modules; more deopt/fallback tests (`jit_deopt2.lua`); CI runs the tracing suite on Windows (no C++ there: fuzzer skipped); tracing-JIT profiling switches documented in `tools/README.md`, winprof attributes trace samples itself; `tools/benchmarks/many.lua` in the repo.
- [x] 222-benchmark run (method JIT, before the carrying change): 162 of 231 tests faster than C++, 49 slower (148 wins / 35 losses beyond 3%).
- [x] Rerun after carrying (2026-12-06, binary of `33a40fa`): method JIT 163 faster / 44 slower / 26 even over 233 rows, geomean 0.79 (the old parser in `benchrep.sh` also turned some timing samples into extra rows; sol's `5dfd866` fixed that). The rows that looked worse (`string.gsub` short string 1.14, `table.find` 1.21, mandel 1.15) are code layout of that one binary: interleaved A/B of the pre-carrying build against `main` at `5dfd866`, 8 pairs: gsub 0.998, table.find 1.000, numbers 1.004, mandel 0.990, scimark 0.945, matrixmult 0.815.
- [x] Clean rerun on `main` (`590bc0d`, 2026-12-06, machine idle): 164 of 217 faster than C++, 48 slower, 184 within 3%, geomean 0.770. README tables refreshed. Slowest: proxy arithmetic 1.32, `pcall` yield 1.17, air 1.14, `TableFind: tables` 1.13 (noise: A/B against the build before `1fb858d` is 1.006), table arithmetic 1.12, gsub short string / xpcall return 1.10, life / pcmmix 1.09.
- [x] [sol] metamethod-call: keep numeric tag checks inline and send string operands to a separate conversion function. Unsupported tags reach the existing metamethod lookup without calling the converter.
- [x] [sol] table-find: `table.find` over numbers 1.12x: an SSE2 pair scan reduces the numeric array scan cost on x86-64. Mixed types, nil terminators, and the remaining element types use scalar comparisons.
- Moved to round 4: carries that survive join points (`life`), exit-stub emission time.

## Round 4: finish the list (2026-12-07)

Claude:
- [x] [Claude] Tracing JIT bad cases (section 2): ack (recursive function traces), voxelgen, stinky-richards, `SqrtSum: ^0.5`, charonvg-rgba, zef, vibechess: all done (see section 2).
- [x] [sol] Compile bit32 / integer / buffer builtins and `vector.create` inside traces (round 6, see section 2).
  - [x] ack, voxelgen, `SqrtSum: ^0.5` (2026-12-07). Traced, interleaved A/B against `main`, 3 to 9 pairs: ack 0.20, voxelgen 0.13 (276 to 36 ms; method JIT ~37), `SqrtSum: ^0.5` 0.10, controlflow-recursive 0.53, qt 0.60, zef 0.73, qsort 0.74, luau_interp 0.82, raytrace 0.85, ppm 0.92, regex 0.93; geomean 0.915 over the 65 full programs. Four changes:
    - a function trace that exits on 1 call in 8 (after 256 exits) is dropped and its function left to the method JIT (ack: the paths after the first guard end in recursive calls with variable results, no side trace follows them; test `trace_func_drop.lua`);
    - the single-step interpreter's per-instruction JIT state (`TICK`, `STOP_*`) are `#[thread_local]` statics, not `thread_local!` (an OS TLS key and a guard call per access on this target): voxelgen 308 to 80 ms;
    - a loop trace whose exits send frames to the single-step interpreter is dropped once those interpreter runs cost more cycles than the trace runs (both sampled 1 in 16 with `rdtsc`): voxelgen 80 to 36 ms. A rule on the exit count alone dropped ppm's useful traces (1.17x);
    - `x^0.5` is recorded as `sqrtsd` and `x^3` as two multiplies, as the method JIT and C++ native code do (test `trace_pow_const.lua`: -0, infinities and NaN match C++).
    - [x] stinky-richards (2026-12-08): the hook of functions that can call themselves ran on 1 call in 16 of every such function, also when nothing recursed (15 million calls, 10% of the run): it now looks less often each time the function still isn't recursing (16 to 4096 calls). A recording stopped by a builtin the method JIT inlines no longer retries (it would stop at the same call). Traced, against c21c5f8, 5 pairs: stinky-richards 0.955 (level with the method JIT), chess 0.96, others even; 3 pairs over the 67 full programs: geomean 0.994. charonvg-rgba is level with the method JIT since 590bc0d. Calling the loop hook every 8 back edges before a loop is hot was tried and dropped: it moves where recording starts (tictactoe 1.16).
    - Left: tictactoe 1.025 (same traces and exit counts as `main`; method JIT even, so code layout of the hook), n-body within noise (0.95 to 1.05 between runs). An `on_backedge` short-trip check was tried and dropped (n-body-oop 1.10).
- [x] [Claude] Fixed a tracing-JIT bug that was already in `main` (2026-12-08): rebuilding a sunk table at a trace exit calls an allocator, and the registers saved around that call missed the sources of values stored only at the exit (a loop index converted from an integer). At the back-edge GC exit the loop index came back as garbage and the loop ran again from it: `tools/tc/meta.lua` gave wrong sums with `LUAU_TRACE_HOTLOOP=48` on Windows (about 2 runs in 3) and always on Linux. Codex (read-only review) found two more of the same kind, also fixed: another sunk table's first-iteration flag, and the up-recursion stack check using allocatable `r8`/`r9` before its exit. New stress flag `LUAU_TRACE_GCEXIT=1` (every back-edge GC check exits); the suite runs it over `tests/jit`, `tests/trace` and as a third mode of the trace matrix (now 696 cases).
  - Known, not fixed: the unwind data covering the code region describes the method JIT's entry stub, not trace frames (traces have their own frame), so an error that *unwinds* (not longjmps) through a trace helper would get a wrong stack walk. Errors inside traces in coroutines (`lua_resume`'s protector unwinds) were tested on Windows and match C++; and the longjmp path skips MXCSR/x87 control restore (as C++'s `LUAI_THROW` with longjmp does).
- [x] [Claude] `life` (1.09x C++): the profile showed no carry problem (joins and loop instructions ~10% of the time) but 20 `GETTABLE`s per cell, each row loaded, stored to the stack, then re-read with its tag tested by the next `GETTABLE` (the C++ code is the same). A value loaded for a `GETTABLE` that indexes it right after now has its tag checked at the source and its pointer kept in a register (the stack copy stays). `life` 23.0 -> 19.3 ms (C++ 21.2). Method JIT, 3 pairs over the full programs: geomean 0.996, n-body-oop 0.94, blake2b_bit32 0.95, matrixmult / sha3 0.96, vibechess 0.97; scimark 1.08 and xxh64_int64 1.05 are layout (scimark's hot `lu_factor` loop compiles to the same instructions with the change off; xxh64 equal on/off in one binary). Test `jit_table_hint.lua`. Reviewed by Codex (it found that MOVE took the table hint for a vector; fixed).
  - Carries across join points (Codex's design: a fixed-register contract at joins, `while` loops) not done: `life` no longer needs it. Kept as an idea for loops whose bodies branch.
- [x] [Claude] Optimizer time (section 2), incremental part: `5c08d3d`, recording 12% and optimizing 14% faster on `many.lua` (200 traces), IR identical on 260 traces. Sol finished the exit stubs in round 5. The structural change (snapshot deltas or fold-while-recording) is not done: see section 2.
- [x] [Claude] Linux x64 JITs (section 7): both JITs, tested under WSL (Arch, glibc).
- [x] [Claude] Full traced run (2026-12-08, `main` at `fb126af`, same binary, method JIT vs `LUAU_TRACE=1`, 3 interleaved runs, 188 benchmark rows from the full programs and micro tests): traced geomean **0.70** of the method JIT, 66 rows faster beyond 3%, 32 slower. Slowest traced: `tostring` micro tests 9-16x (number-to-string in traces), `table.unpack` 1.7x, tictactoe 1.6x, controlflow-recursive 1.27, `TableFind` micro tests 1.22-1.26, trig 1.22, 3d-raytrace 1.19.
  - **Decision: tracing stays opt-in.** The run also found programs that fail only when traced. Fixed in this round: a builtin call whose arguments end at the stack top (`table.insert(t, math.sin(i))`: wrong argument count after an exit; TableSort, sql, compiler-physics), side traces losing the values their parent's exit left in registers when their entry snapshot was emptied by instruction reordering (physics), and the `jit` global renamed to `luaurs_jit` (scripts take `jit.status()` for LuaJIT: scimark). Still failing traced: http, markdown (crash), sat, zef, basic (intermittent) - listed in `tools/trace_known_failures.txt`; `tools/tracebench.sh` (in the suite) runs every benchmark program traced and fails on any new one.
  - [x] [Claude] sat, zef, basic, physics, raytrace (2026-12-08): one bug. A side trace that starts inside inlined calls (sat: two calls deep, in `lit_var` from `lit_value` from `solver_propagate`) had an entry snapshot without those frames, so when its entry check failed (stack room) the interpreter resumed the outer function at the callee's pc. The recorder now gives snapshot 0 the parent's frames and stack top. After the fix: sat 6/6, zef 18/18 (about half failed before), basic, physics, raytrace 6/6 each.
  - [x] [Claude] http and markdown (2026-12-08), the last two. http: guards on a CALL whose arguments run to the stack top (`char(floor(n / 256))`) took their snapshot after the recorder had dropped that top, so an exit there resumed the CALL with a stale top (4 arguments to `char`); the recorder's `call_snapshot` keeps it (tests/trace/trace_call_top.lua). markdown: a side trace's inherited values that only its entry snapshot lists were dead to the register allocator, so several shared one register, and the entry checks' exit wrote it to all their slots; they now live until the entry checks. All 76 programs run traced as with the method JIT (tools/trace_known_failures.txt is empty); the seven listed ones pass 6 runs in 6. Next: the slow rows above, then rerun.
  - [x] [Claude] Traces after a state is closed (2026-12-08, found by Codex with the `match` test run at several levels in one process): the recorder's register-liveness cache was keyed by function address and never dropped, so a function allocated where a freed one was (the -O2 run after the -O0 one) got the old bytecode's liveness and its trace lost a live register (wrong sum). `forget_proto` now drops it (and `no_int` / `link_cells` entries, also keyed by address).

sol (prompt: `prompt-for-sol-4.md`):
- [x] [sol] metamethod-arith: no gain, closed. The native single-result return shortcut was neutral for proxy arithmetic and slightly slower for table arithmetic. In 21 interleaved pairs, method JIT table 21.0008 → 22.1546 ms (paired 1.0143x), proxy 21.8021 → 21.6053 ms (0.9957x). Tracing table 0.0476 → 0.0476 ms (1.0000x), proxy 21.6547 → 21.7522 ms (1.0036x). These metatables are frozen and already cache arithmetic metamethods.
- [x] [sol] table-marshal: copy `table.pack` and VM `SETLIST` slots in bulk. Let the VM handle vararg lists that need array growth instead of tracing each insertion. Against `c21c5f8` over 15 pairs, traced `{...}` 23.83 → 6.69 ms, traced `{n=select(...), ...}` 35.03 → 10.43 ms, method JIT `table.pack` 8.90 → 8.41 ms.
- [x] [sol] pcall paths. Complete the protected handler when a native callee returns, then resume its caller in the same native entry. Default method JIT, 15 alternating A/B pairs: `pcall` with yield 26.14 → 24.74 ms (C++ 23.80), `xpcall` return 3.22 → 2.59 ms (C++ 2.95), `pcall` return 3.08 → 2.29 ms (C++ 2.94).
- [x] [sol] strings (done by Codex, gpt-6.2-sol, reviewed by Claude). Default method JIT against `a1bf005`, 12 alternating A/B pairs for the focused cases.
  - Short `string.gsub` uses a stack buffer for literal single-byte replacements with the default limit. The repository micro dropped from 69.14 to 35.65 ms over 8 pairs. The focused loop fell from 137.73 to 64.82 ms (C++ 135.04 ms).
  - `string.format` reads existing string arguments directly for `%*` and `%s`. Dynamic two-string interpolation fell from 119.19 to 109.35 ms and plain `%s %s` from 102.56 to 93.86 ms. Numeric interpolation showed no repeatable gain and is closed (86.93 to 86.17 ms).
  - A weak cache invalidated by the GC epoch avoids remapping and interning repeated short inputs. `string.upper` fell from 28.74 to 13.76 ns per call and `string.lower` from 27.75 to 13.27 ns per call.
  - Interning compares the first and last word of 8–16-byte strings after the existing hash and length checks. The short-concat control went from 67.54 to 62.13 ms over 12 pinned pairs and from 80.16 to 68.89 ms over 14 unpinned pairs.
  - The 64 repository rows averaged 0.993x by paired geomean over 8 pairs. Slower rows did not reproduce consistently in 12 unpinned pairs.
- [x] [sol] air and pcmmix. On a cache miss, large global environments resolve present string keys without calling generic indexing. Default method JIT, 11 alternating pairs: air 1341.57 → 1147.74 ms (paired 0.895x, C++ 921.08). The narrow buffer-write experiment for pcmmix showed no repeatable gain and was dropped: 1.0080 → 1.0046 ms (paired 1.004x, 21 pairs).
- [x] [sol] binary-trees first iteration closed after the Windows pre-fault experiment (section 5).

## FFlags: one typed flag registry (idea from the user, 2026-12-06)

The registry includes Luau feature flags, JIT tuning and diagnostics, and GC pacing. Existing `LUAU_*` aliases are read at initialization. Explicit flag settings take precedence.

- [x] [sol] fflags-registry: `luau-common/src/fflags.rs`, one registry of typed flags (bool and int), each with a name, default, description and a class: **feature** (Luau's own FFlags, same names as C++ so `--fflags=LuauX=true` works the same), **tuning** (hot-loop thresholds, max trace length, carry limits, inlining limits), **debug** (dumps, logs, the `NO<PASS>` switches).
  - Read once into static atomics: no environment lookups or locks in hot paths (most current flags already cache; keep it that way).
  - Set from the CLI (`--fflags=`, `--fflags-list`), from the embedding API (`luaurs::set_fflag(name, value)` before creating a state), and from the old `LUAU_*` variables as aliases, so tools and tests keep working.
  - Flags that can change program behaviour (anything but tuning/debug) are marked so: behaviour identical to C++ Luau stays the default.
  - Tuning flags to add (constants hard-coded today, mostly chosen on the six shootout programs):
    - tracing JIT: `HOTEXIT` (10), `EXIT_STORM_LIMIT` (16), `LARGE_STORM_TRACE` (1024), side-trace caps (64/256), max trace length, max traces;
    - method JIT: `CARRY_MAX` (6 xmm), `CARRY_MAX_G` (3), inlining limits, `CARRY_TRIES`, `MAX_RECOMPILES`;
    - GC pacing (goal, step size), defaults exactly C++'s (`collectgarbage("count")` must match).
  - No new on/off switches for optimizations beyond debug: every switch is a code path the suite can't cover in all combinations. The suite runs the defaults plus a few stress settings.
- [x] [sol] **FFlags docs** (asked by the owner, 2026-12-12). [FFlags reference](docs/fflags.html) covers all 105 registered flags, with CLI, Rust and environment precedence. Linked from the README and all 25 docs navigation menus. Refresh or check the table with `tools/gen_fflags_docs.py`.
- [x] [sol] tuning-sweep: measured 235 scores over three pairs. The best screened profile failed the corpus regression and correctness checks, so the registry defaults are retained. See `tools/sweep_flags.py`.

## Round 5 (2026-12-12): owner requests

- [x] [Claude] **`fs` library** (asked by the owner): native `fs` global named after Lune's (readFile/readFileBuffer/writeFile/appendFile, readDir/writeDir, removeFile/removeDir, isFile/isDir/exists, metadata, move/copy, cwd). Opened by the CLI; in the Rust crate only with `Options::fs_library` (off by default). `docs/fs.html`, tests in `tests/jit/fs_lib.lua` and the embedding tests.
- [x] [Claude] **Docs restyle** (asked by the owner): dark by default, near-black neutral surfaces, hairline borders, one blue accent (in the spirit of Starlight / Mintlify docs); no gradients or aurora. Same markup.
- [x] [Claude] Tried and dropped (no gain, measured): a full-width per-site `GETGLOBAL` cache in the method JIT for big global tables (`air` 1054 vs 1028 ms, within noise; sol's interpreter-side fix for the same misses is kept), and a generation counter in trace CSE (see section 2).

## Round 6 (2026-12-13): GC and strings (owner request)

The owner saw `"Luau_" .. tostring(i)` 1.3x slower than C++ after a big table and asked for GC work. **Decision (owner):** the GC may differ from C++ in memory numbers and pacing (`collectgarbage("count")`, when cycles run) if that makes it faster; program results stay identical.

- [x] [Claude] String table shrink back to C++'s rule (`de10492`): halved below a quarter full, not a sixteenth. The table counts in the heap the GC paces against; after a 1M-element table died the string loop settled at 3-6 MB of heap instead of ~200 KB, new strings landing in cold memory. Quiet machine: 140 -> 137 ms (C++ 133); under memory-bandwidth load 228 -> 147 ms.
- [x] [Claude] Method JIT left native code on every NEWCLOSURE / DUPCLOSURE (their step returns past the CAPTUREs; non-linear steps compared the pc and jumped to the interpreter's dispatch), so the rest of the iteration ran interpreted. Linear now, CAPTURE translates to nothing: closure + arithmetic loop 111 -> 73 ms (C++ 47), closure + table reads 86 -> 52 ms (C++ 51). Test `tests/jit/jit_closure_capture.lua`.
- [x] GC benchmark set (9 allocation patterns, 5 interleaved runs against C++, quiet machine): `string.format` churn 0.61, concat buffers 0.59, table growth 0.65, tree build 0.78, small tables 0.83, binary-trees style 0.86, string churn 0.95, string churn with a 1M live table 0.99, **closure creation 1.58** (22 vs 15 ns per closure).
- [ ] [open] Closure creation in native code: C++ inlines NEWCLOSURE (one `luaF_newLclosure` call, captures stored inline, no GC check per closure); ours runs the interpreter's step. Profile: allocation and freeing dominate in both; the remaining 7 ns is not explained yet (not page churn: keeping empty pages changed nothing; not the step around it: a dedicated native helper, `luaF_newLclosure` + captures + GC check called straight from native code, measured 78 vs 81, 59 vs 60 and 122 vs 121 ms over 5 runs: noise, dropped). Next suspect: the allocation / free path itself (`luaM_newgco_` 27% of the closure loop against C++'s 19%).
- [ ] [sol, partial] **Generational / young-object collection.** `LuaursGenerationalGC` defaults to false. The nursery runs during string churn once two collections show a stable live heap of at least 4 MiB. A minor sweeps young pages and promotes pages with survivors. Old objects use the existing barriers in both JITs. Table- and closure-heavy allocation phases use incremental collection. Extending the nursery to those workloads remains open.
  - Across 16 interleaved A/B pairs, string churn with a 1M-element live table measured 330.82 → 269.40 ms in the method JIT and 304.71 → 270.64 ms with tracing (paired ratios 0.810 and 0.867). C++ with `--codegen` measured 352.03 and 352.64 ms. The depth-18 case was 1.019x and 1.004x, and the noisy table grow/drop case was 1.028x and 0.992x. Across seven pairs the six shootouts were 0.993–1.001x and 0.997–1.020x.
  - Broader nursery policies were tried and dropped. The unrestricted policy took 1.451x as long for the depth-18 tree in the method JIT and 1.396x for the binary-trees-style case with tracing. Restricting eligibility to string-heavy allocation still left slowdowns in later cases of the mixed GC benchmark. The standalone depth-18 tree was level over nine pairs. The retained policy requires a stable heap and completes a full collection when the allocation pattern changes.
- **Faster-GC roadmap** (owner's list, 2026-12-13, assessed for Luau). In order:
  1. [sol, round 8, partial] **Generational (young) space.** The opt-in nursery is available for string churn on a stable large heap. Broader allocation patterns still need a policy that avoids mixed-workload regressions.
  2. [ ] **Bump allocation in the young space**: today a fresh page is bump-allocated, after that allocation pops a scattered free list. A young space emptied by each minor cycle can always bump (sequential, cache-friendly), and is cheap for the JITs to inline.
  3. [ ] **Compiler/runtime cooperation**: (a) inline allocation in the method JIT and trace code (bump + limit check, call out only when full); (b) no write barrier for stores into objects allocated earlier in the same block (still white, can't be black); (c) escape analysis in the method JIT so closures and tables that never leave a function are not allocated (the tracing JIT already sinks allocations).
  4. [ ] **Background page freeing**: hand swept, empty pages to another thread to release. Small, low risk.
  - Not doing: **TLABs** (one mutator thread per VM: the young-space bump pointer already is the TLAB); **compaction / copying** (Luau exposes raw addresses: `lua_tostring` / userdata pointers in the C API, table and string addresses embedded in traces as constants; a copying nursery could move only objects whose address never escaped, hard to prove, and a non-moving young space gets most of the locality); **colored pointers / concurrent marking** (needs a read barrier on every pointer load in the interpreter and both JITs: slower everywhere).
- Tried: keeping empty GC pages instead of freeing them (closure churn 115 vs 117 ms, no change); `GC_GOAL` 300 makes string churn 5x slower (bigger heap, more cache misses in interning), 150 within noise.

## Plan: faster than C++ Luau and LuaJIT on everything (2026-12-13)

The owner's rule (top of this list): results identical, implementation free. This is the list of what has to change to win everywhere, not only on the shootouts. A row counts as done only when it is **faster than both** C++ Luau (JIT) and LuaJIT 2.1, by interleaved A/B on a quiet machine.

**What must not change**, because scripts can see it:
- `luaS_hash` as the hash of table keys. It decides `pairs`/`next` order. The interning table may use a different hash or layout.
- Error messages and bytecode (`tools/bccheck.sh`).
- Number formatting.
- Library semantics.

### P1. Strings (today: C++ speed, the slowest row of the owner's benchmark)

Profile of `s = "Luau_" .. tostring(i)`: 54% in the interning table (`luaS_newlstr` 39%, rehash 15%), 14% freeing dead strings, ~17% building them.

1. [x] [claude] **Stop rehashing the table every GC cycle** (`gcstr`, 2026-12-14). Three changes:
   - shrink only when the table was under a quarter full over the whole cycle (the peak at atomic);
   - the bucket array is allocated outside the GC heap, so growing it no longer raises the heap goal;
   - when the table must grow past twice the strings that survived the last sweep, and the GC is paused, the cycle starts now. After the owner's 1M-element Table Write, the heap trigger was ~25 MB away and ~125k dead strings stayed interned. C++ avoided that only by when its cycle happened to fall.

   Quiet machine, median of 5, ms:

   | Case | Before | After | C++ |
   |---|---:|---:|---:|
   | Owner's String Operations | 146 | **101** | 129 |
   | Fresh churn | 123 | 100 | 138 |
   | After a big dead table | 126 | 99 | 127 |
   | Steady state | 125 | 96 | 128 |

   Cost: dropping a huge live table right after string churn can cost one extra cycle (small-table churn after it: ~40 → ~60 ms, once). gcbench total still improved (1868 → 1802).
2. [open] **Interning table built for cache misses.** Tried, slower, kept on branch `exp-strtab-openaddr`: open addressing with the hash stored next to the pointer. The 16-byte slots double the table, and a miss probes to the end of its run: 120 vs 107 ms fresh, 180 vs 130 after a big table, even at half full. What is left, by profile: `luaS_newlstr` ~45% (chain walks touch each string) and freeing ~19% (unlink walks the chain again). Next ideas:
   - an 8-byte slot (32-bit hash + 32-bit page-relative pointer);
   - a bucket array of hash tags beside the chains;
   - removing dead strings in one pass over the table at sweep instead of unlinking per free.
   - Tried, no gain: chains at half load instead of full (grow at nuse > size/2): 98/99/91 vs 97/102/95 ms, noise.
3. [~] **Don't intern strings that never need it.**
   - [x] [claude] (2026-12-14) `tostring(x)` feeding a `..` passes a number through. A load-time pass marks exact runs (string constants and `tostring(local / constant)` only, so no `__concat` can run) with a private builtin id. The concatenation formats the number into its buffer, so no intermediate string is made or interned. Owner's String Operations: 101 → 48–60 ms (C++ 129). Byte-identical to C++ in every mode (`tests/jit/jit_tostring_concat.lua`, `tools/tc/tostrcat`).
   - [open] The general case:
   - intern lazily, when the string is first used as a table key or compared by pointer;
   - in traces, fuse `"a" .. tostring(i) .. b` into one buffer write and one allocation, as LuaJIT's string buffers do.

   Every pointer-equality site must handle uninterned strings: list them first.
4. [x] **Integer `tostring` / concat fast path.** Already there: `luai_num2str` formats integers below 2^53 with `luai_int2str`.
5. [open] **`string.format`:** parse each format string once and cache the spec, keyed by the interned format string.
6. [x] [claude] (2026-12-14) **Short strings.**
   - One-byte strings are interned and fixed on first use, then come from `global_State::onechar`.
   - Interning compares of 2–7 bytes use overlapping 16/32-bit loads.
   - The method JIT calls the builtin directly for a FASTCALL whose arguments are in the CALL's registers (`string.sub(s, i, j)`); before, that was an interpreter step.
   - `string.sub` ns: 1 byte 14.2 → 7.8 (C++ 10.6); 7 bytes 24.3 → 14.3 (C++ 16.0); 16 bytes 23.8 → 21.6 (C++ 26.4). An `s:sub(i, i) == c` loop: 512 ms (C++ 656).

### P2. Values and tables (LuaJIT's 8-byte values against our 16)

1. [open] **NaN-boxed 8-byte `TValue`** (multi-week, the biggest structural change). It halves the memory traffic of arrays, stacks and upvalues. It is the reason `table.insert` is 10 vs 5 ns and `pairs` 2.3 vs 1.5 ns against LuaJIT. Vectors need a boxed or out-of-line form, and C API users never see `TValue`. Prototype first: a branch with only arrays NaN-boxed, measured on `table.insert`, heapsort and binary-trees.
2. [open] **Small hash parts in the table's own block** (branch `exp-colo-node`, not merged). Quiet machine, ms, 3 runs each:
   - raytrace 510 → 460 (−10%), physics 632 → 589 (−7%), sql 933 → 906, air 620 → 603;
   - but compiler-physics, whole run, 2700 → 3020 (+11%): AST nodes are cloned from small templates and then grow, paying for the room and the move-out.
   - Colocating only DUPTABLE clones (not NEWTABLE) keeps the wins and makes richards neutral, but not compiler-physics.
   - Needed: per-template growth feedback (a clone has no link to its template; 8 bytes per table is too much), or room only for templates whose clones were seen not to grow.
3. [open] **Array part without per-slot tags** for all-number and all-table arrays (typed arrays behind a tag on the table, falling back on a mixed store).
4. [open] **`pairs` / `ipairs` / `next`** fully compiled in the method JIT, not just in traces, with no call per step.
5. [~] **Append (`t[#t+1]`, `table.insert`)** inline in the method JIT, with the length kept in the table header (no border search).
   - [x] (2026-12-14) `#t` follows an append inline: the cached border steps by one in `luaH_getn`'s fast path. 13.7 → 12.4 ns (C++ 14.7, LuaJIT 5.5). What is left is mostly GC marking of the growing array (P2.1).
   - `ipairs` in the method JIT: 2.9 ns per element, same as C++ (LuaJIT 0.5, our tracing JIT 0.84). FORGLOOP is native but stores its state and the value to the stack each step. Next: keep the index in a register and the value typed.

### P3. GC and allocation (see round 6 and its faster-GC roadmap)

1. [sol] Generational young space: merged behind `LuaursGenerationalGC`. Widen it from string churn to tables and closures, then make it the default once it wins.
   - Tried (2026-12-14): its trigger without the string conditions, live heap ≥ 4 MB / 1 MB / 256 KB. raytrace, physics, richards and sql all within noise or worse: the minor collector sweeps whole young pages, so tables need more than a new trigger.
   - Tried: GC_GOAL 250 / 300 instead of 200. raytrace −15% at 300, but air +6–13%, and the owner's String Operations 55 → 244 ms at 250. Mixed: default unchanged.
2. [open] Bump allocation in the young space; both JITs allocate inline (pointer bump + limit check, no call).
3. [open] Write-barrier elision for stores into objects allocated in the same trace or block.
4. [open] Pacing tuned for speed, not for C++'s numbers: a goal that adapts to the allocation rate, and sweeping that frees whole dead pages without visiting their objects.
5. [open] Closure creation inline in the method JIT (round 6: still ~7 ns behind C++'s JIT per closure).

### P4. JITs

1. [open] **Tracing JIT on by default.** It needs a full benchmark run with no row slower than the method JIT, and a warm-up (trace build) cost low enough for short scripts.
2. [open] **Trace build time.** The optimizer is 93 ms for 200 traces: fold and CSE while recording (as LuaJIT does) rather than in later passes.
3. [open] **Method JIT:** register allocation across basic blocks, type feedback from the interpreter (specialize on observed types, with a guard), and inlining small Lua callees.
   - [x] [claude] (2026-12-14) **Loop OSR.** The interpreter's FORNLOOP / FORGLOOP / JUMPBACK go back into native code when the function has it (`dispatch_loop`, generated by `tools/gen_threaded.py`). Before, a function whose native code bailed mid-loop interpreted the rest of the call, and a loop called once never ran its recompiled code. Metamethod arithmetic loop: 514 → 437 ms (C++ 435).
   - [x] [claude] (2026-12-14) **GETGLOBAL / SETGLOBAL per-instruction node cache.** The bytecode's 8-bit slot hint (C++'s cache) can't reach past node 255. SETGLOBAL had no native path. zefbench air: GETGLOBAL step was 33% of the profile.
   - [x] [claude] (2026-12-14) **NAMECALL walks the object's collision chain** instead of taking the step (air: NAMECALL step 6.8% + `luaV_gettable` 11.7%, both gone). air profile 12815 → 6599 samples; air 663–675 ms vs C++ 722 (was 850 vs 740).
   - [open] Lua metamethods (`__add`, `__index` functions, ...) called from native code re-enter the VM (`callTMres` → `luau_execute`). The metamethod loop above is level with C++: to win, push the metamethod's frame like a CALL and resume in native code.
   - [open] `pcall` + `coroutine.yield` per coroutine: 23.4 vs 21.5 ms (C++). The profile is coroutine creation and GC marking of thread stacks.
4. [open] **Interpreter against LuaJIT's interpreter** (`--no-codegen` vs `luajit -joff`): measure it. LuaJIT's is hand-written assembly. If we trail, consider a generated threaded interpreter (one handler per opcode, the dispatch in each).

### P5. Measuring "everything"

1. [claude] **One matrix** (`tools/beat_all.sh`, at Idle, run only with the owner's OK). It covers every `bench/tests` program, the round-3 micro operations (section 3) and the owner's benchmark, in three columns (ours, C++ JIT, LuaJIT where the script runs there). A row is red if either reference beats us. This list is driven from its red rows.
2. [claude] The README tables come from that matrix, not by hand.

## 1. Release and docs

- [x] **v0.2.0 released** (2026-12-05): https://github.com/spjreach/luaurs/releases/tag/v0.2.0.
- [x] README: method-JIT table and count refreshed (164 of 217).
- [x] **v0.3.0 released** (2026-12-13): https://github.com/spjreach/luaurs/releases/tag/v0.3.0.

## 2. Tracing JIT (`LUAU_TRACE=1`) against LuaJIT

**We're now ahead of LuaJIT on all six shootout benchmarks**, including warm-up. We used to trail on spectral-norm (~1.07), fannkuch-redux (~1.02) and binary-trees (~1.01). Milliseconds, median of 7, 2026-12-06 (also in the README):

| Benchmark | luaurs + tracing | C++ Luau (JIT) | LuaJIT | Ours ÷ LuaJIT |
|---|---:|---:|---:|---:|
| mandel | 9.0 | 150.0 | 30.7 | 0.29 |
| heapsort | 16.7 | 39.8 | 22.0 | 0.76 |
| n-body | 3.1 | 8.5 | 3.3 | 0.93 |
| spectral-norm | 1.9 | 37.3 | 2.0 | 0.95 (`sn_1000` steady state: 0.96) |
| fannkuch-redux | 23.1 | 48.5 | 23.3 | 0.99 |
| binary-trees | 57.9 | 91.8 | 59.7 | 0.97 |

| Stage of trace build (`many.lua`, 200 traces) | Before | Now |
|---|---|---|
| record | ~85 ms | 52 ms |
| optimize | ~100 ms | 93 ms |
| codegen | ~90 ms | 64 ms (exit stubs 25 ms) |

- [x] [Claude] (2026-12-13) Optimizer schedule, measured and dropped: every trace in `many.lua` ran the pass cycle 3 times. (1) `redundant` and `forwarding` feed each other (a resolved load exposes repeated field lookups): settling them in an inner loop saves a round but changed 55 of 8677 traces (an in-process check running both schedules on each trace over all 154 benchmark programs), so not kept unproven. (2) A DCE that removed no Phi need not restart the quiet count: identical on all 8677 traces, but optimize 79.3 vs 80.4 ms (5 pairs), noise: dropped. The repeated rounds are not where the time is.
- [x] [sol] (round 7) **Optimizer time: first structural change.** Snapshot-heavy traces share one replacement per original instruction ref through the fixed-point pipeline, integer narrowing and constant reordering. The optimizer writes the entries back before table sinking. This cuts repeated walks of the roughly 199 snapshots × 30 entries in n-body.
  - `many.lua` (200 traces), 15 alternating pairs against `042dfa4` with stage and pass timing enabled. Record 49.37 → 49.16 ms, optimize 83.62 → 80.98 ms, codegen 58.60 → 58.53 ms. The median paired optimize ratio was 0.967. With pass timing disabled, another 15 pairs gave 82.78 → 79.63 ms (0.961 paired).
  - The narrower prototype that stopped before integer narrowing was within noise (83.76 → 82.21 ms, 11 pairs). The extended version matched IR in all 8,489 same-trace comparisons across `bench/tests` and `many.lua`. The six shootouts showed no repeatable slowdown in tracing or method JIT mode over 15 pairs.
  - Further structural options are full snapshot deltas or folding and CSE during recording (as LuaJIT emits IR).
  - 2026-12-12 profile (`many.lua`): cse 11% of trace building, then `close_with` 10.5%, x64 compile 10%, redundant 5%, hoist_consts reorder 4.6%. Tried: CSE invalidating table addresses with a generation counter instead of `retain` per table move: identical IR on 225 traces, no gain (cse 16.9 vs 15.8 ms, 7 pairs, within noise), reverted.
- [x] I64 ops with a constant first operand compile (see the top of this list).
- [x] Trace selection is deterministic: binary-trees and spectral-norm each gave one dump in 12 of 12 runs (addresses normalised, hex and decimal), with the machine under load.
- [x] [Claude] (round 4) Fix the tracing JIT's bad cases from the 2026-12-06 run (`LUAU_TRACE=1`, 203 of 233 rows before the PC was switched off): 137 faster than C++, 60 slower. Worst, against C++: `murmur128_int64` 22.9x, `xxh64_int64` 10.3x, `stinky-richards` 7.5x, `vector: create` 7.4x, voxelgen 7.3x, `SqrtSum: ^0.5` 6.9x, pcmmix 6.8x, `sha512_bit32` 5.7x, ack 4.9x, `TableMarshal: {...}` / `{n=select,...}` 3.7-3.8x, `charonvg-rgba` 2.9x, `sha512_int64` 2.4x, also zef 1.43, `GC: Boehm tree` 1.20, vibechess 1.13. Causes, by profile:
  - [x] bit32 / integer / buffer builtins and `vector.create` were recorded as generic C calls (~10 ns each) that the method JIT compiles inline: a recording that meets one now aborts and the loop stays with the method JIT (`LUAU_TRACE_KEEPBUILTINS=1` for the old way, covered by a jitdiff pass in the suite). Traced, old -> new ms: murmur128_int64 21.9 -> 0.63, xxh64_int64 21.4 -> 0.83, sha512_bit32 24.8 -> 4.0, sha512_int64 7.4 -> 1.4, pollard_rho_bit32 207 -> 37, pcmmix 3.7 -> 0.61, `vector: create` 21.7 -> 2.9, qoi 114 -> 51; the other benchmarks using those libraries within 2.6%. (`vector.dot`/`magnitude` stay traced: n-body-vector needs its trace.) The round 6 implementation is below.
  - [x] [sol] Compile bit32, integer, buffer and vector builtins inside traces (`961532c`). Buffer bounds checks and exceptional bit32 shifts exit at the original FASTCALL. The regression tests cover conversion edge cases, buffer aliasing and error text, integer overflow and vector results.
    - Seven interleaved pairs against `5c08d3d`. Paired traced ratios were 0.862 for Murmur128 int64, 0.968 for XXH64 int64, 0.807 for SHA-512 bit32, 0.840 for SHA-512 int64, 0.387 for Pollard rho bit32, 0.795 for pcmmix, 0.751–0.759 for QOI and 0.083 for vector creation. Murmur128 and XXH64 bit32 were 0.451 and 0.427.
    - The six shootout controls were 0.992–1.002 with tracing and 0.941–1.000 with the method JIT. N-body-vector was 1.002 traced. XXH64 int64 traced was 1.025 relative to the method JIT.
  - [x] ack (4.9x): a recursive function trace exits on almost every call; such traces are now dropped (`c21c5f8`, ack 0.20 against the build before).
  - [x] [sol] `TableMarshal: {...}` / `{n=select,...}` (3.7x): `8242005` (traced 0.28-0.30).
  - [x] voxelgen, `SqrtSum: ^0.5` (`c21c5f8`), stinky-richards (`27060ef`), charonvg-rgba (`590bc0d`): level with the method JIT or better. See round 4 above.
  - [x] zef and vibechess speed: after this round's fixes traced zef equals the method JIT (34.9 vs 35.1 ms) and vibechess is 1.02x (5 interleaved pairs).
  - [x] **[Claude] Wrong result, traced zef** (fixed 2026-12-08: the side-trace entry snapshot lacked the inlined frames, see round 4; found 2026-12-08, already in `main` before round 4): `bench/tests/vibemark67/zef.lua` with `LUAU_TRACE=1` fails its LinkedList self-test (`0,0,0,...` instead of `0,1,2,...`) in about half the runs. Intermittent because the GC trigger depends on measured time (`lgc.rs` `getheaptrigger`, as in C++). Deterministic with two debug switches kept in the worktree `../luaurs-zefbug` (branch `claude/zefbug`, not pushed): `XDET=400000` (fixed GC trigger) and `XMAXSIDE=n` (only the first n side traces compile): 117 fails, 116 passes, so side trace id 228 (parent: root id 190, tag 103, exit 74) causes it. `XFORCE=i` (also there) makes trace 228 exit at instruction i: exiting at its snapshot 15 (pc 5) is fine, at snapshot 16 (pc 8, three inlined frames, only loads in between) breaks the result; each of `LUAU_TRACE_NOINHERIT` / `NOTAKEOVER` / `NOSIDE` / `NOSTRBYTE` / `NOTHREADED` hides it but also changes which side traces compile. Checked and ruled out: the four inherited registers (numbers, written back by its snapshots), takeover (none for this trace), GC inside trace helpers (they don't collect). Next step: compare the stack and frames that snapshot 16's exit builds with what the interpreter has at that point (pc 8 of the innermost inlined frame). Codex's attempts at this were blocked by OpenAI's content filter.
- [x] [sol] Shared restore handler for sunk-table and interrupt exits, including their deferred conversions. Ordinary shared exits now build spill and register tables in one pass. On `many.lua`, 15 alternating A/B pairs against the parent: exit stubs 38.02 → 21.65 ms, total codegen 93.60 → 74.05 ms. Fannkuch-redux 25.42 → 25.23 ms. All 200 traces had identical IR after address normalization.
- [x] Keep `int64` loop variables in registers across iterations: done in the method JIT (round 3, register carrying).
- [x] Tracing JIT on by default? **No, not yet** (2026-12-06 run, above): it stays opt-in until the bad cases are fixed and a full run shows no regressions against the method JIT.

## 3. Everyday operations against LuaJIT (ns per operation)

| Operation | Ours | LuaJIT | Status |
|---|---|---|---|
| `table.insert` / `t[#t+1]=` | ~10 | 5 | mostly structural (16-byte values against 8-byte ones); sol's attempt showed no gain |
| `string.sub` | 2.6–2.9 | 1.5 | improved from 3.5 by sol's integer-keyed cache |
| `tostring` + concat | **58.5** | 65.5 | **faster than LuaJIT** (was 76) |
| `string.format` | 80–87 | 67 | three fast paths merged; the rest is string interning (`luaS_hash` must not change) |
| `pairs` / `ipairs` | 2.3 / 0.8–1.4 | 1.5 / 0.5 | sol's attempt showed no gain |
| `string.upper` (constant input) | 1.4 | 0.5 | |

## 4. C++ Luau's benchmark suite (method JIT, the default)

luaurs wins 164 of 217 (2026-12-06, clean run). The gaps are round-4 tasks below.

- [x] Re-run the benchmark comparison and refresh the README (round 3).

## 5. Garbage collection and memory

- [x] `sol/gc-first-run`: merged (mark fast path for array-only tables).
- [x] [sol] binary-trees first iteration. Pre-faulting fresh Windows GC pages showed no repeatable gain and was dropped. In 15 alternating pairs, method JIT first iteration 89.90 → 92.40 ms and steady state 87.20 → 89.20 ms. Tracing first iteration 70.20 → 68.60 ms and steady state 64.20 → 64.70 ms. Page batching, free-page bookkeeping and exact-size pages also showed no repeatable gain in earlier rounds.

## 6. Correctness, testing and tooling

- [x] Tooling in the repo (`tools/`), stress modes in the suite, opcode coverage (see the top of this list).
- [x] More deoptimization and fallback tests (`jit_deopt2.lua`, round 3).
- [x] CI runs `tools/big_nobench.sh` on a Windows runner (round 3; without C++ Luau there, so the fuzzer is skipped).
- [x] `--coverage` tracks modules loaded with `require` (round 3).

## 7. Platforms and features

- [x] [Claude] **JITs on Linux x64** (2026-12-08): the generated code already used the SysV convention everywhere; what changed is the code memory (`mmap`) and its unwind data (a DWARF CIE/FDE given to `__register_frame`, the libgcc form; LLVM libunwind gets the FDE), the fast error path (`luau_rt_try`/`luau_rt_longjmp` in ELF assembly) and the `cfg` gates. `tools/big_nobench.sh` runs its trace matrix without PowerShell. Linux suite: matrix 696/696, sweeps 59x5, jitdiff all modes, cargo test (fuzz skipped: no C++ Luau build there). Speeds close to Windows (mandel: interpreter 56 ms, method JIT 37, traced 1.9). Reviewed by Codex (read-only).
- [ ] [you] macOS x64 and arm64: no hardware here to test them.
- [x] [you] Luau's type checker, linter and autocomplete: **decided 2026-12-13, not porting.** It doesn't change how code runs or its speed (types are ignored at run time, as in C++ Luau), and Luau's `Analysis` library is larger than everything ported so far. Use the official `luau-analyze` / luau-lsp, which read luaurs code (same syntax); only the luaurs-only extensions (`match`, `enum`, `async`, `?`, ...) are unknown to them.
- [x] JIT profiling tools in-tree: `tools/winprof.py`, `LUAU_TRACE_TIME` / `LUAU_TRACE_ADDR`, documented in `tools/README.md` (round 3).
- [ ] [you] Publish the crates on crates.io (the package repo is `Downloads/luaurs`): needs your crates.io account.

## 8. Housekeeping

- [x] Deleted merged branches on GitHub: `sol/trace-exit-restore`, `sol/trace-record-speed`, `sol/string-sub`, `sol/tostring-concat`, and this round's `sol/spectral-loop`, `sol/side-trace-entry`, `sol/gc-first-run`, `sol/deterministic-traces`, `sol/tools-in-repo`, `sol/todo-handoff`.
- [ ] [you] Retire `trace-hybrid` (Claude deletes it if you say so), or keep pushing `main` to it.

## 9. Experimental syntax: Rust-style extensions (idea from the user, 2026-12-08)

luaurs-only syntax, each behind its own feature flag in the registry (off by default, like `DebugLuauUserDefinedClasses`), so with the flags off parsing and bytecode stay identical to C++ Luau. Each extension is lowered by the compiler to bytecode that already exists, so the interpreter and both JITs run it with no new opcodes. New words are contextual keywords (like `type` and `continue`): `match`, `when`, `async` and `await` stay usable as names. Each comes with conformance-style tests, a page in `docs/`, and runs of the fuzzer and trace matrix with the flag on.

- [x] [Codex, reviewed by Claude] **`match` expression and statement** (`LuaursMatch`, `--fflags=LuaursMatch=true` or `LUAU_MATCH=1`; done 2026-12-08, `docs/match.html`, `tests/conformance/luaurs_match.luau` run at -O0/-O1/-O2 in one process):
  ```luau
  local size = match value
      when 1, 2, 3 then "small"
      when 4..=9 then "medium"
      when { x = n } if n > 10 then "big point"
      when s: string then s:upper()
      else "other"
  end
  ```
  Patterns: literals, several per arm (`1, 2, 3`), inclusive/exclusive ranges (`a..=b`, `a..b`), table destructuring with bindings (`{ x = n, y = _ }`, `{ first, second }` for array parts), type tests with a binding (`s: string`, checked with `typeof`), `_`, and an `if` guard. Arms are tried in order; with no `else` and no matching arm the result is `nil` (a statement form does nothing). Lowers to a chain of comparisons and jumps.
- [x] [Claude] **Destructuring `local`** (`LuaursDestructure`, 2026-12-12): `local { name = n, age = a } = person`, `local { first, second } = list` (positions, as in `match`), nested, `_`. Nothing is tested (missing fields give nil); a non-table raises `cannot destructure <type>` with the line. `tests/conformance/luaurs_destructure.luau`.
- [x] [Claude] **`if let`** (`LuaursIfLet`, 2026-12-12): `if let pattern = v then ... elseif let ... else ... end`, the same patterns as a `match` arm, bindings scoped to the `then` block; `let(x)` stays a call. `tests/conformance/luaurs_iflet.luau`.
- [x] [Claude] **`async` / `await`** (`LuaursAsync`, 2026-12-12): `async function` (named, method, `local`, anonymous) compiles to `task.asyncfn(function ... end)`: a call starts the body at once in a new thread and returns it (the task). `await e` compiles to `task.await(e)`: the task's results, or its error raised; the caller is parked and the scheduler resumes it when the task finishes; where it can't yield, `await` runs scheduled work itself. Native Rust in `ltasklib.rs`, state in a weak-keyed registry table. Test `tests/jit/luaurs_async.lua` (all jitdiff modes), docs in `docs/task.html`.
- [x] [Claude] `task.all({...})` / `task.race({...})` (2026-12-12, taken from sol's task 6): native, yielding through continuations; waiters are one-shot tokens, so a race's losers don't resume the winner's thread again. In `tests/jit/luaurs_async.lua` and `docs/task.html`.
- [x] [Claude] **Ranges in numeric `for`** (`LuaursRanges`, 2026-12-12): the parser rewrites `for i in a..=b do` / `a..b` into `for i = a, b` / `a, b - 1`, so the same `FORNPREP`/`FORNLOOP` code. `tests/conformance/luaurs_ranges.luau`.
- [x] [Claude] **`?` early return** (`LuaursTry`, 2026-12-12): `expr?` returns `nil, err` from the current function when the first value is nil (from an inlined function: from that function only). Any expression. `tests/conformance/luaurs_try.luau`.
- All four: documented in `docs/match.html`; tested at -O0/-O1/-O2, interpreter, method JIT and tracing (hot-loop 1); bytecode with the flags off identical to C++ (`bccheck.sh`, 9 settings).
- [x] [Claude] **`enum` declarations with payloads** (`LuaursEnum`, 2026-12-13): `enum Shape { Circle(r), Rect(w, h), Empty }` declares a local frozen table; a variant with fields is a constructor checking its argument count, giving a frozen `{ r, r = r, tag = "Shape.Circle" }`; one without is that value. `match` / `if let` patterns `Shape.Circle(p)` check the tag and match the payload by position. Compiles to one call of the native `table.enum` (registered only with the flag), not the class runtime: simpler, and patterns need no runtime type. `docs/match.html#enums`, `tests/conformance/luaurs_enum.luau`.

## Rules for any change

1. Behaviour identical to C++ Luau. The bytecode stays byte-identical (`tools/bccheck.sh`).
2. Prove every speed-up with interleaved A/B medians, and prove no slowdown elsewhere.
3. Build at BelowNormal priority and run tests and benchmarks at Idle. Run new JIT code under the 1 GB / 30 s watchdog (`tools/safe_run.ps1`).
4. Full suite (`tools/big_nobench.sh`) green on exactly what is pushed to `main`.
