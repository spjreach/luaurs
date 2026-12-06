#!/usr/bin/env bash
# Differential tests: every script in the suite must print the same with the
# interpreter, the regular JIT and (with TRACE=1) the tracing JIT.
#
#   bash tools/jitdiff.sh                      # tests/jit, interpreter vs JIT
#   SUITE=tests/trace bash tools/jitdiff.sh    # tracing-JIT stress scripts
#   TRACE=1 SUITE=tests/trace bash tools/jitdiff.sh
#   TRACE=1 STRESS=1 bash tools/jitdiff.sh     # also tracing on the plain
#       interpreter (--no-codegen) and with LUAU_TRACE_SHORTTRIP=0 (traces
#       entered even on a loop's last iterations: exits much harder)
#
# The first line of a test may carry extra CLI flags:
#   -- jitflags: --fflags=...
cd "$(dirname "$0")/.."
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) EXE_SUFFIX=.exe ;;
  *) EXE_SUFFIX= ;;
esac
BIN=${BIN:-./target/release/luau${EXE_SUFFIX}}
SUITE=${SUITE:-tests/jit}
TRACE=${TRACE:-0}
STRESS=${STRESS:-0}
fail=0
norm() { sed -E 's/0x[0-9a-fA-F]+/ADDR/g'; }
# one run: its output, then the coverage.out it wrote (--coverage tests: the
# hit counts must match between modes too)
run() {
  rm -f coverage.out
  timeout 60 "$BIN" "$@" 2>&1
  local rc=$?
  if [ -f coverage.out ]; then cat coverage.out; rm -f coverage.out; fi
  return $rc
}
for f in "$SUITE"/*.lua; do
  # A test may need extra CLI flags (for example fflags for experimental syntax).
  flags=""
  first=$(head -n 1 "$f")
  case "$first" in
    "-- jitflags:"*) flags="${first#-- jitflags: }" ;;
  esac
  a=$(run $flags --no-codegen "$f"); ra=$?
  b=$(run $flags --codegen "$f"); rb=$?
  # table/function addresses differ between runs
  a=$(printf '%s\n' "$a" | norm); b=$(printf '%s\n' "$b" | norm)
  if [ "$a" == "$b" ] && [ $ra -eq $rb ]; then
    if [ "$TRACE" = 1 ]; then
      modes=trace
      [ "$STRESS" = 1 ] && modes="trace trace-interp trace-shorttrip"
      bad=
      for mode in $modes; do
        case $mode in
          trace) c=$(LUAU_TRACE=1 run $flags --codegen "$f"); rc=$? ;;
          trace-interp) c=$(LUAU_TRACE=1 run $flags --no-codegen "$f"); rc=$? ;;
          trace-shorttrip) c=$(LUAU_TRACE_SHORTTRIP=0 LUAU_TRACE=1 run $flags --codegen "$f"); rc=$? ;;
        esac
        c=$(printf '%s\n' "$c" | norm)
        if [ "$a" != "$c" ] || [ $ra -ne $rc ]; then
          echo "DIFF $f $mode (exit $ra vs $rc)"
          fail=1
          bad=1
          diff <(printf '%s\n' "$a") <(printf '%s\n' "$c") | head -8
        fi
      done
      [ -z "$bad" ] && echo "ok   $f ($modes)"
    else
      echo "ok   $f"
    fi
  else
    echo "DIFF $f (exit $ra vs $rb)"
    fail=1
    diff <(printf '%s\n' "$a") <(printf '%s\n' "$b") | head -8
  fi
done
exit $fail
