#!/usr/bin/env python3
"""Sweep Luau fast flags using the in-script scores from tools/benchrep.sh."""

import argparse
import math
import os
from pathlib import Path
import re
import statistics
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
GRID = [
    "HOTLOOP=2,8,16,32,56,100,200",
    "HOTEXIT=2,5,10,16,32",
    "MAX_TRACE_LEN=1000,2000,4000,8000",
    "CARRY_MAX_G=2,3,4",
]


def flag_grid(spec):
    name, sep, values = spec.partition("=")
    values = list(dict.fromkeys(values.split(",")))
    if not sep or not re.fullmatch(r"[A-Za-z_][A-Za-z0-9_]*", name):
        raise argparse.ArgumentTypeError("expected NAME=VALUE[,VALUE...]")
    if any(not re.fullmatch(r"(true|false|-?\d+(?:\.\d+)?)", value) for value in values):
        raise argparse.ArgumentTypeError("expected numeric or boolean values")
    return [f"{name}={value}" for value in values]


def flag_setting(spec):
    for assignment in spec.split(","):
        if len(flag_grid(assignment)) != 1:
            raise argparse.ArgumentTypeError("expected NAME=VALUE assignments")
    return spec


def read_scores(args, setting):
    env = {
        key: value
        for key, value in os.environ.items()
        if not key.startswith(("LUAU_TRACE", "LUAU_CODEGEN")) and key != "LUAU_DBG_CARRY"
    }
    flags = "--codegen" + (f" --fflags={setting}" if setting else "")
    env.update(FLAGS=flags, K="1", LC_ALL="C", BENCHREP_RUST_TSV="1",
               BENCHREP_PATTERN=args.pattern, BENCHREP_TIMEOUT=str(args.timeout),
               LUAU_TRACE="1" if args.mode == "trace" else "0")
    result = subprocess.run(
        [args.bash, "tools/benchrep.sh"],
        cwd=ROOT,
        env=env,
        text=True,
        stdout=subprocess.PIPE,
        check=True,
    )
    scores = {}
    for line in result.stdout.splitlines():
        fields = line.split("\t")
        if len(fields) != 3:
            raise ValueError(f"invalid benchrep TSV row: {line}")
        script, label, score = fields
        key = (script, label)
        value = float(score)
        if key in scores or not math.isfinite(value) or value <= 0:
            raise ValueError(f"invalid or duplicate score for {script} / {label}: {score}")
        scores[key] = value
    if not scores:
        raise ValueError("benchrep produced no scores; check the pattern and RBIN")
    return scores


def compare(args, setting, known_keys):
    pairs = {}
    for i in range(args.pairs):
        order = ("", setting) if i % 2 == 0 else (setting, "")
        measurements = {variant: read_scores(args, variant) for variant in order}
        old, new = measurements[""], measurements[setting]
        if known_keys is None:
            known_keys = old.keys()
        for side, scores in (("defaults", old), (setting, new)):
            if scores.keys() != known_keys:
                missing = sorted(known_keys - scores.keys())
                extra = sorted(scores.keys() - known_keys)
                raise ValueError(f"benchmark set changed for {side}; missing {missing}, extra {extra}")
        for key in old:
            a, b = pairs.setdefault(key, ([], []))
            a.append(old[key])
            b.append(new[key])
        print(f"{setting}: pair {i + 1}/{args.pairs} ({len(old)} benchmarks)",
              file=sys.stderr, flush=True)

    ratios = []
    for (script, label), (old, new) in sorted(pairs.items()):
        ratio = statistics.median(b / a for a, b in zip(old, new))
        ratios.append(ratio)
        print(f"{setting}\t{script}\t{label}\t{statistics.median(old):.3f}\t"
              f"{statistics.median(new):.3f}\t{ratio:.5f}")
    sys.stdout.flush()
    mean = math.exp(statistics.fmean(map(math.log, ratios)))
    print(f"{setting}: geomean {mean:.5f}x, worst {max(ratios):.5f}x "
          f"({len(ratios)} benchmarks, {args.pairs} pairs)", file=sys.stderr, flush=True)
    return known_keys, mean, max(ratios)


def main():
    git_bash = Path(os.environ.get("ProgramFiles", "C:/Program Files")) / "Git/bin/bash.exe"
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--bash", default=str(git_bash) if os.name == "nt" and git_bash.is_file() else "bash")
    parser.add_argument("--pattern", default=".*", help="benchrep file regex (default: all)")
    parser.add_argument("--mode", choices=("trace", "method"), default="trace")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--flag", type=flag_grid, action="append", help="NAME=VALUE[,VALUE...], repeatable")
    group.add_argument("--setting", type=flag_setting, action="append", help="combined NAME=VALUE settings, comma-separated")
    parser.add_argument("--pairs", type=int, default=3, help="interleaved pairs per setting")
    parser.add_argument("--timeout", type=int, default=120, help="seconds allowed per benchmark process")
    args = parser.parse_args()
    if min(args.pairs, args.timeout) < 1:
        parser.error("--pairs and --timeout must be positive")

    configurations = args.flag or ([args.setting] if args.setting else [flag_grid(spec) for spec in GRID])
    print("setting\tscript\tbenchmark\tdefault_ms\tcandidate_ms\tpaired_ratio", flush=True)
    keys = None
    for grid in configurations:
        results = []
        for setting in grid:
            keys, mean, worst = compare(args, setting, keys)
            results.append((mean, worst, setting))
        mean, worst, setting = min(results)
        print(f"Best in grid: {setting}, geomean {mean:.5f}x, worst {worst:.5f}x",
              file=sys.stderr, flush=True)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        sys.exit(str(error))
