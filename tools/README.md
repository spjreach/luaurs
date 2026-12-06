# Luaurs verification tools

On Windows use Git Bash with PowerShell, Python and Cargo on PATH. Set
`LUAU_REF` to the C++ Luau executable and `LUAJIT` to the LuaJIT executable.
Build the Rust release binaries before running the tools.

- `bash tools/big_nobench.sh` runs the watchdog matrix, five conformance
  configurations, JIT differentials, 600 fuzz cases and release tests.
- `bash tools/bccheck.sh` compares all nine bytecode configurations with
  the C++ compiler alongside `LUAU_REF`. Set `LUAU_REF_COMPILE` if it lives
  elsewhere. The script generates the reference blobs in a temporary directory.
- `BENCHES=sn_1000 N=11 bash tools/ab.sh` compares interleaved in-script
  scores in milliseconds. Omit `BENCHES` for the six shootout programs.
- `powershell -File tools/safe_run.ps1 -Script tools/tc/mand.lua -Out out.txt`
  runs one script with a 1 GB and 30 second watchdog.
- `python tools/winprof.py target/release/luau.exe tools/benchmarks/sn_1000.lua`
  samples on Windows with `nm`, `objdump` and `addr2line` on PATH.
  Use `WINPROF_FOCUS` and `WINPROF_FILE` for line attribution.

## Profiling and debugging the tracing JIT

All are environment variables read by `luau.exe` with `LUAU_TRACE=1`:

- `LUAU_TRACE_TIME=1`: time spent recording, optimizing and generating
  code (exit stubs separately), printed at exit. `benchmarks/many.lua`
  builds 200 traces: the trace-build benchmark.
- `LUAU_TRACE_LOG=1` (`=2` for abort reasons): every trace started,
  compiled, aborted and exited. `python tools/trace_report.py log.txt`
  summarizes such a log (`--json` too).
- `LUAU_TRACE_DUMP=<dir>`: the IR of every installed trace, one file each,
  named by entry and parent exit so runs can be compared;
  `LUAU_TRACE_DUMP_RAW=1` keeps the recording ids instead.
- `LUAU_TRACE_ASM=<dir>`: each trace's machine code, for
  `objdump -D -b binary -m i386:x86-64 -M intel <dir>/trace-N.bin`.
- `LUAU_TRACE_ADDR=1`: each trace's address range on stderr.
  `LUAU_TRACE=1 python tools/winprof.py target/release/luau.exe x.lua`
  sets it and attributes samples to traces and their hottest offsets.
- Stress and bisection: `LUAU_TRACE_HOTLOOP=<n>` (hot-loop threshold),
  `LUAU_TRACE_SHORTTRIP=0` (enter traces even on a loop's last
  iterations), `LUAU_TRACE_REGS=<n>` (fewer registers: more spills),
  `LUAU_TRACE_CYCLES=1` (the old timing-based heuristics), and the
  `LUAU_TRACE_NO<PASS>` switches that turn one optimization off each.

The trace corpus is in `tc/`. The matrix uses the fixtures named in
`big_nobench.sh`. Benchmark variants and the bytecode fixture are in
`benchmarks/`. Start the suite and benchmarks at Idle process priority
and build at BelowNormal.
