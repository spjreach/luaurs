#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
# (CI has no C++ Luau: everything runs except the fuzzer against it)
if [[ -z ${LUAU_REF:-} && ${CI:-} != true ]]; then
    echo "Set LUAU_REF to the C++ Luau executable" >&2
    exit 2
fi
temp=$(mktemp -d)
trap 'rm -f -- "$temp/stdout" "$temp/stdout.err" "$temp/result" "$temp/fuzz"; rmdir -- "$temp"' EXIT
# safe_run SCRIPT FLAGS: runs luau on SCRIPT (stdout and stderr to
# $temp/stdout and $temp/stdout.err) with a time and memory cap; prints
# "exit N" (or KILLED). Windows: tools/safe_run.ps1; elsewhere: timeout and
# ulimit.
case $(uname -s) in
    MINGW*|MSYS*|CYGWIN*)
        runner=$(cygpath -aw tools/safe_run.ps1)
        out=$(cygpath -aw "$temp/stdout")
        safe_run() {
            powershell -NoProfile -ExecutionPolicy Bypass -File "$runner" -Script "$1" -Out "$out" -Flags "$2"
        }
        ;;
    *)
        safe_run() {
            local rc=0
            # (the flags are split into words on purpose)
            # shellcheck disable=SC2086
            (ulimit -v $((4 << 20)) || exit 125; exec timeout -k 5 30 nice -n 19 ./target/release/luau $2 "$1") > "$temp/stdout" 2> "$temp/stdout.err" || rc=$?
            if [[ $rc = 124 || $rc = 137 ]]; then echo "KILLED"; else echo "exit $rc"; fi
        }
        ;;
esac
matrix() {
    local failed=0 count=0 cases case regs hot mode script result flags shorttrip gcexit
    cases="strfmt hpairs strops append fields tostr strget regentry rectrace selfrec innerfirst rndassert storehoist setlistgc colo ccallmut kzero intfall accum modphi ifconv nested field call1 uvalias alias branchy gcstore builtins cmp methods multret tables sidecall ccalls misc forg meta mb inl forg2 closures vec cmpmm varargs byref callback yields multires narrow sink links sinkphi bodyre intind uvptr ictl concache globcache ncchain tostrcat"
    for case in $cases; do
        script="tools/tc/$case.lua"
        for regs in 99 1; do
            for hot in 56 2 1; do
                count=$((count + 1))
                if ! result=$(LUAU_TRACE=1 LUAU_TRACE_REGS=$regs LUAU_TRACE_HOTLOOP=$hot safe_run "$script" "") ||
                    [[ $result != "exit 0" && $result != "exit 1" ]] ||
                    ! cat "$temp/stdout" "$temp/stdout.err" | diff --strip-trailing-cr -q - "tools/tc/ref_$case.txt"; then
                    echo "$case BAD regs=$regs hotloop=$hot ($result)" >&2
                    failed=$((failed + 1))
                fi
            done
        done
    done
    # stress: tracing on the plain interpreter, traces entered even on a
    # loop's last iterations, and GC exits (sunk tables rebuilt) at every back
    # edge of traces that allocate
    for case in $cases; do
        script="tools/tc/$case.lua"
        for mode in interp shorttrip gcexit; do
            for hot in 56 2; do
                count=$((count + 1))
                flags= shorttrip=1 gcexit=
                [[ $mode = interp ]] && flags=--no-codegen
                [[ $mode = shorttrip ]] && shorttrip=0
                [[ $mode = gcexit ]] && gcexit=1
                if ! result=$(LUAU_TRACE=1 LUAU_TRACE_SHORTTRIP=$shorttrip LUAU_TRACE_GCEXIT=$gcexit LUAU_TRACE_HOTLOOP=$hot safe_run "$script" "$flags") ||
                    [[ $result != "exit 0" && $result != "exit 1" ]] ||
                    ! cat "$temp/stdout" "$temp/stdout.err" | diff --strip-trailing-cr -q - "tools/tc/ref_$case.txt"; then
                    echo "$case BAD $mode hotloop=$hot ($result)" >&2
                    failed=$((failed + 1))
                fi
            done
        done
    done
    echo "matrix: $((count - failed))/$count passed"
    [[ $failed = 0 ]]
}

sweep() {
    if ! bash sweep.sh > "$temp/result" 2>&1; then
        cat "$temp/result"
        return 1
    fi
    grep -xE '=== [0-9]+ passed, 0 failed ===' "$temp/result"
}
conformance_and_jits() {
    local hot suite
    matrix
    for hot in 56 2 1; do LUAU_TRACE=1 LUAU_TRACE_HOTLOOP=$hot sweep; done
    LUAU_TRACE=1 LUAU_TRACE_REGS=2 sweep
    sweep
    for hot in 56 2 1; do
        LUAU_TRACE_HOTLOOP=$hot TRACE=1 bash tools/jitdiff.sh
        LUAU_TRACE_HOTLOOP=$hot TRACE=1 SUITE=tests/trace bash tools/jitdiff.sh
    done
    LUAU_TRACE_REGS=1 TRACE=1 SUITE=tests/trace bash tools/jitdiff.sh
    # Exercise generic calls for builtins that default to inline trace IR or
    # leave the loop to the method JIT.
    for suite in tests/jit tests/trace; do
        LUAU_TRACE_KEEPBUILTINS=1 LUAU_TRACE_HOTLOOP=2 TRACE=1 SUITE=$suite bash tools/jitdiff.sh
    done
    # stress: traces that allocate take their GC exit (sunk tables rebuilt) at
    # every back edge
    for suite in tests/jit tests/trace; do
        LUAU_TRACE_GCEXIT=1 LUAU_TRACE_HOTLOOP=2 TRACE=1 SUITE=$suite bash tools/jitdiff.sh
    done
    # stress: tracing on the plain interpreter, and traces entered even on a
    # loop's last iterations (LUAU_TRACE_SHORTTRIP=0)
    for hot in 56 2; do
        for suite in tests/jit tests/trace; do
            LUAU_TRACE_HOTLOOP=$hot TRACE=1 STRESS=1 SUITE=$suite bash tools/jitdiff.sh
        done
    done
}

echo "incremental GC"
LUAU_GENERATIONAL_GC=0 conformance_and_jits
echo "generational GC"
LUAU_GENERATIONAL_GC=1 conformance_and_jits
# every benchmark program run traced as with the method JIT: reported, not
# gating (tracing is opt-in, and several traced failures depend on GC timing,
# so they come and go; see tools/trace_known_failures.txt and TODO.md)
bash tools/tracebench.sh || echo "tracebench: traced failures above (not gating; see TODO.md)"
seeds="11 22 33 44 55 66"
if [[ -z ${LUAU_REF:-} ]]; then
    echo "fuzz: skipped (no LUAU_REF)"
    seeds=
fi
for seed in $seeds; do
    if ! PYTHONIOENCODING=utf-8 timeout 900 python tools/fuzz/fuzz.py --seed "$seed" \
        --count 100 --trace --trace-hotloop 2 > "$temp/fuzz" 2>&1; then
        cat "$temp/fuzz"
        exit 1
    fi
    tr -d '\r' < "$temp/fuzz" | grep -x "=== 100 generated, 0 mismatch(es), seed=$seed"
done
if cargo test --release; then
    echo "cargo test exit 0"
else
    status=$?
    echo "cargo test exit $status"
    exit "$status"
fi
