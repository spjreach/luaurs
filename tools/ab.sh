#!/usr/bin/env bash
# Interleaved BENCH_RESULT medians in milliseconds.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${LUAJIT:?Set LUAJIT to the LuaJIT executable}"
suffix=
case $(uname -s) in MINGW*|MSYS*|CYGWIN*) suffix=.exe ;; esac
candidate=${RS:-./target/release/luau$suffix}
pairs=${N:-11}
if [[ ! $pairs =~ ^[1-9][0-9]*$ ]]; then
    echo "N must be a positive number of pairs" >&2
    exit 2
fi
score() {
    "$@" | awk -F '\t' '$1 == "BENCH_RESULT" { value = $3; ++count }
        END { if (count != 1 || value <= 0) exit 1; printf "%.9f\n", value * 1000 }'
}
median() {
    sort -g | awk '{ a[NR] = $1 } END { print (a[int((NR+1)/2)] + a[int((NR+2)/2)])/2 }'
}
for bench in ${BENCHES:-binary-trees fannkuch-redux heapsort mandel n-body spectral-norm}; do
    rust=() jit=()
    script="tools/benchmarks/$bench.lua"
    for ((i=0; i<pairs; i++)); do
        if (( i % 2 == 0 )); then
            r=$(LUAU_TRACE=1 score "$candidate" "$script")
            j=$(score "$LUAJIT" "$script")
        else
            j=$(score "$LUAJIT" "$script")
            r=$(LUAU_TRACE=1 score "$candidate" "$script")
        fi
        rust+=("$r")
        jit+=("$j")
    done
    r=$(printf '%s\n' "${rust[@]}" | median)
    j=$(printf '%s\n' "${jit[@]}" | median)
    ratio=$(awk -v r="$r" -v j="$j" 'BEGIN { printf "%.3f", r/j }')
    echo "$bench: luaurs $r luajit $j ratio $ratio ($pairs pairs)"
done
