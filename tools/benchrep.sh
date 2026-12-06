#!/usr/bin/env bash
# usage: [K=3] [FLAGS=--codegen] benchrep.sh <pattern>...
# Compares the best in-process run time each test reports via bench_support
# (no process startup), min over K processes, Rust port vs reference.
# BENCHREP_RUST_TSV=1 emits the full script, label and Rust score as TSV.
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
R="${RBIN:-$ROOT/target/release/luau.exe}"; C="${LUAU_REF:-$ROOT/../luau-reference-build/luau.exe}"
K="${K:-3}"; FLAGS="${FLAGS---codegen}"
cd "$ROOT/bench"
best() {
  for _ in $(seq "$K"); do
    "$@" 2>/dev/null
  done | tr -d '\r' | awk -F'[|]><[|]' '
    $1 == "" && NF >= 3 {
      score = $3
      sub(/[|][|]_[|][|]$/, "", score)
      if (score ~ /^[0-9.]+([eE][-+]?[0-9]+)?$/ && (!($2 in m) || score + 0 < m[$2] + 0))
        m[$2] = score
    }
    END { for (label in m) printf "%s\t%s\n", label, m[label] }
  ' | sort
}
for pat in "$@"; do
  for f in $(find tests micro_tests gc other \( -name "*.lua" -o -name "*.luau" \) | grep -E "$pat" | sort); do
    if [[ ${BENCHREP_RUST_TSV:-0} = 1 ]]; then
      best "$R" $FLAGS "$f" | awk -F'\t' -v f="$f" '{ printf "%s\t%s\t%s\n", f, $1, $2 }'
    else
      join -t$'\t' <(best "$R" $FLAGS "$f") <(best "$C" $FLAGS "$f") | awk -F'\t' -v f="$f" '{ printf "%-46s %-34s rust=%8.3f ref=%8.3f ratio=%.2f\n", f, substr($1,1,34), $2, $3, ($3 > 0 ? $2/$3 : 0) }'
    fi
  done
done
