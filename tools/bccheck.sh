#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
suffix=
case $(uname -s) in MINGW*|MSYS*|CYGWIN*) suffix=.exe ;; esac
: "${LUAU_REF:?Set LUAU_REF to the C++ Luau executable}"
reference=${LUAU_REF_COMPILE:-$(dirname "$LUAU_REF")/luau-compile$suffix}
candidate=${LUAU_COMPILE:-./target/release/luau-compile$suffix}
temp=$(mktemp -d)
trap 'rm -f -- "$temp/candidate" "$temp/reference"; rmdir -- "$temp"' EXIT
for opt in 0 1 2; do
    for debug in 0 1 2; do
        "$candidate" --binary "-O$opt" "-g$debug" tools/benchmarks/bytecode.luau > "$temp/candidate"
        "$reference" --binary "-O$opt" "-g$debug" tools/benchmarks/bytecode.luau > "$temp/reference"
        cmp "$temp/reference" "$temp/candidate" || { echo "DIFF O$opt g$debug"; exit 1; }
    done
done
echo "bytecode identical to C++ (9 settings)"
