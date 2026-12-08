#!/usr/bin/env bash
# Every benchmark program that runs with the method JIT must also run with
# the tracing JIT (LUAU_TRACE=1): same exit status (most benchmarks check
# their own results). Programs that fail traced and are listed in
# tools/trace_known_failures.txt are reported, not counted (see TODO.md);
# a listed program that passes is reported so it can be taken off the list.
#   bash tools/tracebench.sh        (BIN = the luau executable)
cd "$(dirname "$0")/.."
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) EXE_SUFFIX=.exe ;;
  *) EXE_SUFFIX= ;;
esac
BIN=${BIN:-$PWD/target/release/luau${EXE_SUFFIX}}
known=$(grep -v '^#' tools/trace_known_failures.txt 2>/dev/null | sed 's/[[:space:]]*#.*//' | grep -v '^$')
failed=0 count=0
cd bench
for f in $(find tests -name '*.lua' -o -name '*.luau' | sort); do
  LUAU_BENCH_RUNS=1 timeout 300 "$BIN" --codegen "$f" > /dev/null 2>&1 || continue
  count=$((count + 1))
  if LUAU_TRACE=1 LUAU_BENCH_RUNS=1 timeout 300 "$BIN" --codegen "$f" > /dev/null 2>&1; then
    if grep -qx "$f" <<< "$known"; then echo "tracebench: $f passes now (take it off tools/trace_known_failures.txt)"; fi
  else
    if grep -qx "$f" <<< "$known"; then
      echo "tracebench: $f fails traced (known)"
    else
      echo "tracebench: $f FAILS traced" >&2
      failed=$((failed + 1))
    fi
  fi
done
echo "tracebench: $((count - failed))/$count programs run traced as they do with the method JIT"
[[ $failed = 0 ]]
