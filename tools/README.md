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

The trace corpus is in `tc/`. The matrix uses the fixtures named in
`big_nobench.sh`. Benchmark variants and the bytecode fixture are in
`benchmarks/`. Start the suite and benchmarks at Idle process priority
and build at BelowNormal.
