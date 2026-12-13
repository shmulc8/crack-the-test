#!/usr/bin/env python3
"""Replay the Q18 fourteen-column core obstruction.

The Rust checker partitions the 3,060 four-column deletions into six ranges.
This driver keeps the run reproducible and verifies the aggregate histogram.
"""
from __future__ import annotations

import argparse
import ast
from concurrent.futures import ThreadPoolExecutor
import pathlib
import re
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[2]
MATRIX = ROOT / "matrices" / "beta_Q18_le_10.txt"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--binary", type=pathlib.Path, default=ROOT / "target" / "release" / "repair18")
    parser.add_argument("--jobs", type=int, default=6)
    args = parser.parse_args()
    if args.jobs < 1 or 3060 % args.jobs:
        parser.error("--jobs must be a positive divisor of 3060")
    matrix = MATRIX.read_text()

    def run_shard(shard: int) -> tuple[int, str, dict[int, int]]:
        start = 3060 * shard // args.jobs
        end = 3060 * (shard + 1) // args.jobs
        result = subprocess.run(
            [str(args.binary), "--keep14", str(start), str(end)],
            input=matrix,
            text=True,
            capture_output=True,
            check=True,
        )
        line = next((line for line in result.stdout.splitlines() if line.startswith("keep14 ")), "")
        match = re.search(r"histogram=(\{.*?\})", line)
        prefix = f"keep14 range={start}..{end} tested={end - start}/3060 "
        if not match or not line.startswith(prefix):
            raise RuntimeError(f"incomplete result for shard {shard}: {result.stdout}")
        histogram = ast.literal_eval(match.group(1))
        if sum(histogram.values()) != end - start or any(v <= 0 for v in histogram.values()):
            raise RuntimeError(f"bad histogram for shard {shard}: {histogram}")
        return shard, line, histogram

    merged: dict[int, int] = {}
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        results = list(pool.map(run_shard, range(args.jobs)))
    for shard, line, histogram in results:
        start = 3060 * shard // args.jobs
        end = 3060 * (shard + 1) // args.jobs
        for key, value in histogram.items():
            merged[key] = merged.get(key, 0) + value
        print(f"shard={shard} range={start}..{end} {line}")
    expected = {1: 3031, 2: 28, 3: 1}
    if merged != expected:
        raise SystemExit(f"unexpected aggregate histogram {merged}, expected {expected}")
    print(f"aggregate histogram={dict(sorted(merged.items()))} PASS")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
