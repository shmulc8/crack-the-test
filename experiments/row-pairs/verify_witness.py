#!/usr/bin/env python3
"""Exhaustively verify the checked-in 9-by-15 witness."""
from pathlib import Path

rows = []
for line in Path(__file__).with_name("witness_q9_n15.txt").read_text().splitlines():
    if line.startswith("#") or not line.strip():
        continue
    if set(line.split()) - {"+", "-"}:
        raise SystemExit("invalid sign")
    row = tuple(1 if x == "+" else -1 for x in line.split())
    if len(row) != 15:
        raise SystemExit("wrong row width")
    rows.append(row)
if len(rows) != 9:
    raise SystemExit("wrong row count")
if sum(a != b for a, b in zip(*rows[:2])) != 2:
    raise SystemExit("first two rows must differ twice")
columns = list(zip(*rows))
sums = {tuple(sum(columns[i][r] for i in range(15) if mask >> i & 1)
              for r in range(9)) for mask in range(1 << 15)}
if len(sums) != 1 << 15:
    raise SystemExit("collision")
print("verified 9 x 15: 32768 distinct subset sums")
