# luaurs: what's left

The goal: be **faster than both C++ Luau and LuaJIT everywhere**, with behaviour identical to C++ Luau, then ship it.

Last updated 2026-12-06. `main` has sol's round-2 branches merged on top of the **v0.2.0** release (`bb40910`).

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
- [ ] [Claude] Clean rerun on `main` with the fixed `benchrep.sh` when the machine is quiet, then refresh the README count.
- [ ] [open] Carry registers across `while`/`repeat` loops too (JUMPBACK back edges): `life` (1.12x C++) is all while loops. `record_carry` only runs at FORNLOOP.
- [ ] [sol] metamethod-call: metatable arithmetic 1.12-1.15x C++: profile shows the cost spread over the metamethod call path (`callTMres` 35%, `native_enter`/`native_return` 16%).
- [x] [sol] table-find: `table.find` over numbers 1.12x: an SSE2 pair scan reduces the numeric array scan cost on x86-64. Mixed types, nil terminators, and the remaining element types use scalar comparisons.
- [ ] [open] Exit-stub emission is ~25 ms on many.lua, spread over 1.1M snapshot entries (no per-exit stubs left but the interrupt ones): chaining restore tables between snapshots is the way to cut it.

- [ ] [open] Carry registers across `while`/`repeat` loops too: not useful alone. Carrying needs a loop body with no join points, and `life`'s loop has `and`/`or` branches, so it needs carries that survive join points (a register-state redesign).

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
- [ ] [sol] tuning-sweep (after the registry): use the tuning flags to pick better defaults: a sweep script over `tools/benchrep.sh` / `tools/ab.sh` that tries values (hot-loop 2..200, trace length, carry limits, `CARRY_MAX_G`, side-trace limits) on the 222 benchmarks and reports the geomean. Ship the best as defaults, and keep per-workload profiles (`--fflags-profile=throughput|startup`) only if one set of defaults can't win everywhere.

## 1. Release and docs

- [x] **v0.2.0 released** (2026-12-05): https://github.com/spjreach/luaurs/releases/tag/v0.2.0.
- [ ] [open] README: refresh the method-JIT table against C++ Luau, and the 158/222 count, after a full 222-benchmark run.
- [ ] [open] Release v0.2.1 or v0.3.0 with this round.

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

- [ ] [open] **Optimizer time: needs a structural change.** The cheap, provably safe wins are used up. Every pass still walks every snapshot entry (n-body: ~199 snapshots × 30 entries).
  - Option A: store snapshots as deltas against the previous snapshot, so a rewrite only touches the changed entries.
  - Option B: fold and CSE while recording (LuaJIT's FOLD/CSE as the IR is emitted), which needs fewer later passes.
  - Either is a multi-day change. Require identical IR on n-body and fannkuch, plus the full suite.
- [x] I64 ops with a constant first operand compile (see the top of this list).
- [x] Trace selection is deterministic: binary-trees and spectral-norm each gave one dump in 12 of 12 runs (addresses normalised, hex and decimal), with the machine under load.
- [ ] [Claude] Fix the tracing JIT's bad cases from the 2026-12-06 run (`LUAU_TRACE=1`, 203 of 233 rows before the PC was switched off): 137 faster than C++, 60 slower. Worst, against C++: `murmur128_int64` 22.9x, `xxh64_int64` 10.3x, `stinky-richards` 7.5x, `vector: create` 7.4x, voxelgen 7.3x, `SqrtSum: ^0.5` 6.9x, pcmmix 6.8x, `sha512_bit32` 5.7x, ack 4.9x, `TableMarshal: {...}` / `{n=select,...}` 3.7-3.8x, `charonvg-rgba` 2.9x, `sha512_int64` 2.4x, also zef 1.43, `GC: Boehm tree` 1.20, vibechess 1.13. Causes, by profile:
  - [x] bit32 / integer / buffer builtins and `vector.create` were recorded as generic C calls (~10 ns each) that the method JIT compiles inline: a recording that meets one now aborts and the loop stays with the method JIT (`LUAU_TRACE_KEEPBUILTINS=1` for the old way, covered by a jitdiff pass in the suite). Traced, old -> new ms: murmur128_int64 21.9 -> 0.63, xxh64_int64 21.4 -> 0.83, sha512_bit32 24.8 -> 4.0, sha512_int64 7.4 -> 1.4, pollard_rho_bit32 207 -> 37, pcmmix 3.7 -> 0.61, `vector: create` 21.7 -> 2.9, qoi 114 -> 51; the other benchmarks using those libraries within 2.6%. (`vector.dot`/`magnitude` stay traced: n-body-vector needs its trace.) Better still: compile these builtins inside traces.
  - [ ] ack (4.9x): a recursive function trace exits on almost every call; `handle_exit` / `by_tag_mut` / `func_hook` take ~75%.
  - [ ] `TableMarshal: {...}` / `{n=select,...}` (3.7x): the table is filled slot by slot with rehashes instead of being sized once.
  - [ ] voxelgen (7.3x), stinky-richards (7.5x), `SqrtSum: ^0.5` (6.9x), charonvg-rgba, zef, vibechess: not profiled yet.
- [ ] [open] Exit stubs still generated per exit: sunk-table exits (`materialize`), the interrupt exit and deferred conversions.
- [ ] [open] Keep `int64` loop variables in registers across iterations (README roadmap).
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

luaurs wins 158 of 222. Remaining gaps from the README: `life`, `pcmmix` (~8%), `air` (~7%), `table.find` loops over numbers, `n-body-vector`, and `%s` interpolation (5–8%).

- [ ] [open] Re-run the 222-benchmark comparison (`tools/benchrep.sh` with `LUAU_REF` set), refresh this list, then close the gaps.

## 5. Garbage collection and memory

- [x] `sol/gc-first-run`: merged (mark fast path for array-only tables).
- [ ] [open] binary-trees' first iteration still lags steady state. Sol measured page batching, cheaper free-page bookkeeping and exact-size Windows pages: no repeatable gain. What's left is likely page faults on fresh memory; `collectgarbage("count")` and the pacing defaults must not change.

## 6. Correctness, testing and tooling

- [x] Tooling in the repo (`tools/`), stress modes in the suite, opcode coverage (see the top of this list).
- [ ] [open] More deoptimization and fallback tests (type changes, metamethods).
- [ ] [open] CI: run `tools/big_nobench.sh` on a Windows runner (it needs C++ Luau built there for `LUAU_REF`).
- [ ] [open] `--coverage` doesn't yet track modules loaded with `require` (C++ does, through its require hooks).

## 7. Platforms and features

- [ ] [open] **JITs beyond Windows x64**: Linux and macOS x64 first (the JIT already uses the SysV ABI internally), then arm64.
- [ ] [open] Luau's type checker, linter and autocomplete (not ported).
- [ ] [open] JIT profiling tools in-tree (`LUAU_TRACE_TIME`, `LUAU_TRACE_ADDR` and the sampler, as a supported tool).
- [ ] [open] Publish the crates on crates.io (the package repo is `Downloads/luaurs`).

## 8. Housekeeping

- [x] Deleted merged branches on GitHub: `sol/trace-exit-restore`, `sol/trace-record-speed`, `sol/string-sub`, `sol/tostring-concat`, and this round's `sol/spectral-loop`, `sol/side-trace-entry`, `sol/gc-first-run`, `sol/deterministic-traces`, `sol/tools-in-repo`, `sol/todo-handoff`.
- [ ] [open] Retire `trace-hybrid`, or keep pushing `main` to it: it was identical to `main` and got this round's `main` too.

## Rules for any change

1. Behaviour identical to C++ Luau. The bytecode stays byte-identical (`tools/bccheck.sh`).
2. Prove every speed-up with interleaved A/B medians, and prove no slowdown elsewhere.
3. Build at BelowNormal priority and run tests and benchmarks at Idle. Run new JIT code under the 1 GB / 30 s watchdog (`tools/safe_run.ps1`).
4. Full suite (`tools/big_nobench.sh`) green on exactly what is pushed to `main`.
