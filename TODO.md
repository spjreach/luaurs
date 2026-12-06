# luaurs: what's left

The goal: be **faster than both C++ Luau and LuaJIT everywhere**, with behaviour identical to C++ Luau, then ship it.

Last updated 2026-12-05. `main` is at `e41483f`.

**Owners:** **[sol]** means assigned to sol (GPT-6.2-sol): it pushes `sol/<task>` branches and Claude reviews, tests and merges them. **[claude]** means Claude. **[open]** means nobody has it yet.

## Done since the last version of this list

- Merged sol's `trace-exit-restore`: spill and constant exit entries go through the shared restore.
- Merged `trace-record-speed`: recording on `many.lua` dropped from ~85 to 52 ms.
- Merged `string-sub` (the cache is keyed by truncated integer bounds) and `tostring-concat` (direct prefix + number formatting).
- For each of those, Claude reviewed the code, checked that the IR is identical on n-body and fannkuch, checked the edge cases against C++, and ran the full suite.
- [claude] The optimizer's cleanup loop after narrowing now stops early, as the main loop already did. Same IR, small gain (~2%). The full suite is running; it gets pushed when green.

## 1. Release and docs

- [ ] [claude] **Release v0.2.0.**
  - The version bump to 0.2.0 is in the working tree (every crate pin updated) but not committed. **Waiting on your OK** to commit it.
  - Then: tag `v0.2.0`, build `luau.exe` and `luau-compile.exe`, zip them as in v0.1.0, and publish the GitHub release. The draft notes are in the scratchpad (`release_v020.md`).
- [ ] [open] **README.** Refresh the benchmark tables and the roadmap. The tracing JIT row still says "LuaJIT 2-4x ahead"; it's now at parity or ahead at steady state.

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
- [ ] [sol] `sol/spectral-loop`: spectral-norm's inner loop, 19–20 instructions per iteration against LuaJIT's 17. Keep `L->global` in a register for the interrupt check, and fold the load into `mulsd`.
- [ ] [sol] `sol/side-trace-entry`: hot side traces in fannkuch reload constants and table base/size on every entry.
- [ ] [sol] `sol/deterministic-traces`: trace selection depends on timing (`rdtsc` and storm cycles), so trace sets differ between runs. Make the default deterministic.
- [ ] [open] Exit stubs still generated per exit: sunk-table exits (`materialize`), the interrupt exit and deferred conversions.
- [ ] [open] Keep `int64` loop variables in registers across iterations (README roadmap).
- [ ] [open] Decide whether the tracing JIT can be on by default: the full suite plus the 222-benchmark run with `LUAU_TRACE=1`, with no regressions against the method JIT.
- [ ] [open] Latent bug: a `SHORT_TRIP` change once crashed `tests/jit/jit_deopt.lua`. It was reverted; the root cause is unknown.

## 3. Everyday operations against LuaJIT (ns per operation)

| Operation | Ours | LuaJIT | Status |
|---|---|---|---|
| `table.insert` / `t[#t+1]=` | ~10 | 5 | mostly structural (16-byte values against 8-byte ones); sol's attempt showed no gain |
| `string.sub` | ~3.5 → ? | 2.0 | sol's integer-keyed cache merged; re-measure |
| `tostring` + concat | ~76 → ? | 64 | sol's direct prefix formatting merged; re-measure |
| `string.format` | ~85–92 | 67 | three fast paths merged; the rest is string interning (`luaS_hash` must not change) |
| `pairs` / `ipairs` | 2.3 / 0.8–1.4 | 1.5 / 0.5 | sol's attempt showed no gain |
| `string.upper` (constant input) | 1.4 | 0.5 | |

- [ ] [open] Re-measure this table (`ops.lua` / `ops_lj.lua`) after the merges.

## 4. C++ Luau's benchmark suite (method JIT, the default)

luaurs wins 158 of 222. Remaining gaps from the README: `life`, `pcmmix` (~8%), `air` (~7%), `table.find` loops over numbers, `n-body-vector`, and `%s` interpolation (5–8%).

- [ ] [open] Re-run the 222-benchmark comparison (`tools/benchrep.sh` with `LUAU_REF` set), refresh this list, then close the gaps.

## 5. Garbage collection and memory

- [ ] [sol] `sol/gc-first-run`: binary-trees' first iteration is ~6 ms slower than steady state, because of heap growth (page faults and early collections). `collectgarbage("count")` and the pacing defaults must not change.

## 6. Correctness, testing and tooling

- [ ] [sol] `sol/tools-in-repo`: move the scratchpad test tooling into `tools/` so CI and other machines can run it:
  - `big_nobench.sh`, `bccheck.sh` and its reference files;
  - `safe_run.ps1`, `ab.sh` and `winprof.py`;
  - the `tc/` trace corpus and the benchmark variants.
- [ ] [open] Differential tests: 84 of 96 opcodes covered. Cover the last 12.
- [ ] [open] More deoptimization and fallback tests (type changes, metamethods).

## 7. Platforms and features

- [ ] [open] **JITs beyond Windows x64**: Linux and macOS x64 first (the JIT already uses the SysV ABI internally), then arm64.
- [ ] [open] Luau's type checker, linter and autocomplete (not ported).
- [ ] [open] JIT profiling tools in-tree (`LUAU_TRACE_TIME`, `LUAU_TRACE_ADDR` and the sampler, as a supported tool).
- [ ] [open] Publish the crates on crates.io (the package repo is `Downloads/luaurs`).

## 8. Housekeeping

- [ ] [claude] Drop `stash@{0}` and delete `Downloads\luaurs-claude-foreign-wip-2026-12-02.patch`. Their work landed as `08de6d7`. **Waiting on your OK**, since that deletes data.
- [ ] [open] Delete merged branches on GitHub (`sol/trace-exit-restore`, `sol/trace-record-speed`, `sol/string-sub`, `sol/tostring-concat`).
- [ ] [open] Keep `main` and `trace-hybrid` in sync, or retire `trace-hybrid`.

## Rules for any change

1. Behaviour identical to C++ Luau. The bytecode stays byte-identical (`bccheck.sh`).
2. Prove every speed-up with interleaved A/B medians, and prove no slowdown elsewhere.
3. Build at BelowNormal priority and run tests and benchmarks at Idle. Run new JIT code under the 1 GB / 30 s watchdog.
4. Full suite green before every push to `main`.
