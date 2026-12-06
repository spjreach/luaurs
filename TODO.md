# luaurs: what's left

The goal: be **faster than both C++ Luau and LuaJIT everywhere**, with behaviour identical to C++ Luau, then ship it.

Last updated 2026-12-06. Handoff based on `main` at `6a08fee`. The **v0.2.0** release is at `bb40910`.

**Owners:** **[sol]** means assigned to sol (GPT-6.2-sol): it pushes `sol/<task>` branches and Claude reviews, tests and merges them. **[claude]** means Claude. **[open]** means nobody has it yet.

## Done since the last version of this list

- Merged sol's `trace-exit-restore`: spill and constant exit entries go through the shared restore.
- Merged `trace-record-speed`: recording on `many.lua` dropped from ~85 to 52 ms.
- Merged `string-sub` (the cache is keyed by truncated integer bounds) and `tostring-concat` (direct prefix + number formatting).
- For each of those, Claude reviewed the code, checked that the IR is identical on n-body and fannkuch, checked the edge cases against C++, and ran the full suite.
- [claude] The optimizer's cleanup loop after narrowing now stops early, as the main loop already did. Same IR, small gain (~2%). Pushed (`aef7be4`).
- [claude] **Fixed three wrong-code bugs in the tracing JIT** (`460c56e`), each with a regression test that fails without its fix:
  1. The old `SHORT_TRIP` crash: a value needed only by the exit of an instruction that calls out was not kept alive across the call.
  2. The concat cache inside inlined calls used the wrong frame base: lost upvalue updates and wrong results.
  3. Loads through upvalue pointers were hoisted out of loops that store upvalues.
- [claude] New stress switch `LUAU_TRACE_SHORTTRIP=0`: traces are entered even on a loop's last iterations, which exercises exits much harder.
- [claude] `safe_run.ps1` now reports real exit codes; it used to print an empty one, so crashes only showed up as output differences.
- [claude] README: fresh tracing-JIT numbers against C++ and LuaJIT; removed the stale "can't trace yet" list.

## 1. Release and docs

- [x] **v0.2.0 released** (2026-12-05): https://github.com/spjreach/luaurs/releases/tag/v0.2.0. The full suite passed on the release commit.
- [x] README: tracing-JIT table and roadmap row refreshed (2026-12-05).
- [ ] [open] README: refresh the method-JIT table against C++ Luau, and the 158/222 count, after a full 222-benchmark run.

## 2. Tracing JIT (`LUAU_TRACE=1`) against LuaJIT

At steady state we're at or ahead of LuaJIT on all six shootout benchmarks:

| Benchmark | Ours ÷ LuaJIT |
|---|---|
| mandel | 0.41 |
| heapsort | 0.78 |
| n-body | ~0.98 |
| binary-trees, fannkuch-redux, spectral-norm | ~1.0 |

On the 3-run scores we still trail: spectral-norm ~1.07, fannkuch-redux ~1.02, binary-trees ~1.01. That's warm-up: the time it takes to build traces.

| Stage of trace build (`many.lua`, 200 traces) | Before | Now |
|---|---|---|
| record | ~85 ms | 52 ms |
| optimize | ~100 ms | 93 ms |
| codegen | ~90 ms | 64 ms (exit stubs 25 ms) |

- [ ] [open] **Optimizer time: needs a structural change.** The cheap, provably safe wins are used up: fixpoint early stop, map pre-sizing, the fast hasher, allocation-free operands. Every pass still walks every snapshot entry (n-body: ~199 snapshots × 30 entries).
  - Option A: store snapshots as deltas against the previous snapshot, so a rewrite only touches the changed entries.
  - Option B: fold and CSE while recording (LuaJIT's FOLD/CSE as the IR is emitted), which needs fewer later passes.
  - Either is a multi-day change. Require identical IR on n-body and fannkuch, plus the full suite.
- [ ] [claude] Review [`sol/spectral-loop`](https://github.com/spjreach/luaurs/tree/sol/spectral-loop) at `eb015ae`. The branch keeps the back-edge interrupt check, caches the global pointer when a register is free, and simplifies array addressing. `sn_1000` went from 60.24 to 56.09 ms against the parent (41 pairs). It measured 55.46 ms against LuaJIT's 56.67 ms (31 pairs). The full suite passed.
- [ ] [claude] Review [`sol/side-trace-entry`](https://github.com/spjreach/luaurs/tree/sol/side-trace-entry) at `aeef49e`. The branch reuses proven parent array layout values and loads remaining numeric literals in one instruction. Fannkuch went from 23.91 to 22.88 ms in-script and from 491.41 to 462.48 ms steady state (15 pairs each). Normalised n-body and fannkuch IR matched the parent, and the watchdog and full suite passed. Check the proof for array layout reuse across linked exits.
- [ ] [claude] Review [`sol/deterministic-traces`](https://github.com/spjreach/luaurs/tree/sol/deterministic-traces) at `ee5125c`. Cycle-based heuristics are opt-in via `LUAU_TRACE_CYCLES=1`. Repeated entry failures stop expensive root recompilation, and dumps identify installed traces by entry and parent exit. Binary-trees and spectral-norm each matched across 20 default runs with addresses normalised. `LUAU_TRACE_DUMP_RAW=1` keeps recording IDs for matching logs and assembly. The tracing JIT uses the existing GC pacing policy.
- [ ] [open] Exit stubs still generated per exit: sunk-table exits (`materialize`), the interrupt exit and deferred conversions.
- [ ] [open] Keep `int64` loop variables in registers across iterations (README roadmap).
- [ ] [open] Decide whether the tracing JIT can be on by default: the full suite plus the 222-benchmark run with `LUAU_TRACE=1`, with no regressions against the method JIT.
- [x] The old `SHORT_TRIP` crash: found and fixed (live values across calls with exits).
- [ ] [claude] Review the Mandelbrot exit fix in `sol/deterministic-traces` commit `469e761`. A linked trace could change the active VM frame before the exit handler read it. The fix uses the live frame. Both Mandelbrot cases passed the watchdog, and all 320 stress runs matched C++ output.
- [ ] [open] **Hang with tracing on the plain interpreter** (`--no-codegen` + `LUAU_TRACE=1`, hot-loop thresholds 2/1/56). The negative-step loop `for i = n, 1, -3 do x = 7 - (i - x) end` (in `tc/accum.lua`, also `tests/trace/trace_int_accumulator.lua`) never finishes: the trace keeps exiting through its entry snapshot (snap 2) and the loop makes no progress.
  - It goes away with `LUAU_TRACE_NOICTL=1` or `LUAU_TRACE_NOMODPHI=1`. With the method JIT (the default) it's correct.
  - It's old: the Nov 30 build has it too.
  - Start by comparing the loop slots the interpreter hands the trace with what the method JIT hands it (integer loop control with a negative step).
- [ ] [open] Add to the suite: the stress modes that found these bugs (`LUAU_TRACE_SHORTTRIP=0` with hot-loop 56 and 2, and `--no-codegen` with hot-loop 2), over `tests/jit`, `tests/trace` and the trace corpus, compared against the interpreter with addresses normalised.

## 3. Everyday operations against LuaJIT (ns per operation)

| Operation | Ours | LuaJIT | Status |
|---|---|---|---|
| `table.insert` / `t[#t+1]=` | ~10 | 5 | mostly structural (16-byte values against 8-byte ones); sol's attempt showed no gain |
| `string.sub` | 2.6–2.9 | 1.5 | improved from 3.5 by sol's integer-keyed cache |
| `tostring` + concat | **58.5** | 65.5 | **now faster than LuaJIT** (was 76) |
| `string.format` | 80–87 | 67 | three fast paths merged; the rest is string interning (`luaS_hash` must not change) |
| `pairs` / `ipairs` | 2.3 / 0.8–1.4 | 1.5 / 0.5 | sol's attempt showed no gain |
| `string.upper` (constant input) | 1.4 | 0.5 | |

- [x] Re-measured (2026-12-05).

## 4. C++ Luau's benchmark suite (method JIT, the default)

luaurs wins 158 of 222. Remaining gaps from the README: `life`, `pcmmix` (~8%), `air` (~7%), `table.find` loops over numbers, `n-body-vector`, and `%s` interpolation (5–8%).

- [ ] [open] Re-run the 222-benchmark comparison (`tools/benchrep.sh` with `LUAU_REF` set), refresh this list, then close the gaps.

## 5. Garbage collection and memory

- [ ] [claude] Review [`sol/gc-first-run`](https://github.com/spjreach/luaurs/tree/sol/gc-first-run) at `abcd96f`. The mark phase fast path handles strong array-only tables in the same visit order and charges the same work. Binary-trees' first iteration went from 78.6 to 74.3 ms with the method JIT and from 75.2 to 71.8 ms with tracing (15 pairs each in the repeat). Forced-collection counts matched the parent. The fast path uses the existing page backing, accounting, and pacing policy.

## 6. Correctness, testing and tooling

- [ ] [claude] Review [`sol/tools-in-repo`](https://github.com/spjreach/luaurs/tree/sol/tools-in-repo) at `f87e470`. It adds the suite, watchdog, profiler, trace corpus, benchmark variants, and bytecode reference regeneration under `tools/`. The repository copy passed the full suite.
- [ ] [open] Differential tests: 84 of 96 opcodes covered. Cover the last 12.
- [ ] [open] More deoptimization and fallback tests (type changes, metamethods).

## 7. Platforms and features

- [ ] [open] **JITs beyond Windows x64**: Linux and macOS x64 first (the JIT already uses the SysV ABI internally), then arm64.
- [ ] [open] Luau's type checker, linter and autocomplete (not ported).
- [ ] [open] JIT profiling tools in-tree (`LUAU_TRACE_TIME`, `LUAU_TRACE_ADDR` and the sampler, as a supported tool).
- [ ] [open] Publish the crates on crates.io (the package repo is `Downloads/luaurs`).

## 8. Housekeeping

- [x] Dropped the old stash and deleted the WIP patch file (their work landed as `08de6d7`).
- [ ] [open] Delete merged branches on GitHub (`sol/trace-exit-restore`, `sol/trace-record-speed`, `sol/string-sub`, `sol/tostring-concat`).
- [ ] [open] Keep `main` and `trace-hybrid` in sync, or retire `trace-hybrid`.

## Rules for any change

1. Behaviour identical to C++ Luau. The bytecode stays byte-identical (`bccheck.sh`).
2. Prove every speed-up with interleaved A/B medians, and prove no slowdown elsewhere.
3. Build at BelowNormal priority and run tests and benchmarks at Idle. Run new JIT code under the 1 GB / 30 s watchdog.
4. Run the full suite before pushing a task branch. Claude reviews and merges into `main`.
