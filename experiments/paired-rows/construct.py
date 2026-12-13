#!/usr/bin/env python3
"""Build sign matrices from a small set of explicit detecting seeds."""

import argparse
from functools import lru_cache
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SEEDS = {
    9: ROOT / "matrices/beta_Q15_le_9.txt",
    10: HERE / "seeds/beta_Q17_le_10.txt",
    11: HERE / "seeds/beta_Q19_le_11.txt",
    13: ROOT / "matrices/beta_Q24_le_13.txt",
    14: ROOT / "matrices/beta_Q26_le_14.txt",
    15: ROOT / "matrices/beta_Q29_le_15.txt",
}
# Preserve the original seeds as a named baseline for prior-art comparisons.
NEW_SEEDS = {10: ROOT / "matrices/beta_Q18_le_10.txt"}
ALL_SEEDS = SEEDS | NEW_SEEDS
# The value is b, the number of row pairs. The other child has q-b rows.
SPLIT = {2: 1, 4: 2, 8: 4, 12: 4, 16: 8,
         17: 8, 18: 9, 19: 9, 20: 10, 21: 10, 22: 11, 23: 10,
         24: 12, 25: 12, 26: 13, 27: 13, 28: 14, 29: 13,
         30: 15, 31: 15, 32: 16, 33: 16, 34: 17, 35: 17, 36: 18}
TARGETS = {17: 35, 18: 38, 19: 41, 20: 45, 21: 46, 22: 48, 23: 51,
           25: 56, 26: 60, 27: 62, 29: 69, 33: 83, 34: 86, 35: 89, 36: 93}
FLIP = str.maketrans("+-", "-+")


def read(path):
    rows = tuple(s for s in path.read_text().splitlines() if not s.startswith("#"))
    if not rows or not rows[0] or any(len(s) != len(rows[0]) or set(s) - set("+-")
                                      for s in rows):
        raise ValueError(f"invalid sign matrix in {path}")
    return rows


def pair(left, right):
    a, b = len(left), len(right)
    if not 1 <= b <= a:
        raise ValueError("need a >= b >= 1")
    extra = "+" * (b - 1)
    padded = right + ("+" * len(right[0]),) * (a - b)
    top = tuple(row + pad + extra for row, pad in zip(left, padded))
    bottom = []
    for i in range(b):
        tail = "".join("-" if j == i else "+" for j in range(b - 1))
        bottom.append(left[i] + right[i].translate(FLIP) + tail)
    return top + tuple(bottom)


@lru_cache(None)
def build(q):
    if q == 1:
        return ("+",)
    if q in ALL_SEEDS:
        rows = read(ALL_SEEDS[q])
        if len(rows) != q:
            raise ValueError(f"expected {q} rows")
        return rows
    b = SPLIT[q]
    return pair(build(q - b), build(b))


def pivot(q):
    """Zero-based column chosen for binary projection, inherited from the left."""
    if q in SPLIT:
        return pivot(q - SPLIT[q])
    return {9: 2, 10: 2, 13: 3}.get(q, 0)


def binary(q):
    rows = build(q)
    top, j = rows[0], pivot(q)
    return tuple("".join("1" if (a != b) != (top[j] != row[j]) else "0"
                         for i, (a, b) in enumerate(zip(top, row)) if i != j)
                 for row in rows[1:])


def check_file(path, rows, write):
    text = "\n".join(rows) + "\n"
    if write:
        path.write_text(text)
    if path.read_text() != text:
        raise ValueError(f"{path} does not match the construction")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="regenerate certificates")
    args = parser.parse_args()
    check_file(ROOT / "matrices/M23_le_12.txt", binary(13), args.write)
    for q, n in TARGETS.items():
        rows = build(q)
        if len(rows) != q or any(len(r) != n for r in rows):
            raise ValueError(f"expected {q} x {n}")
        folder = HERE / "certificates"
        check_file(folder / f"beta_Q{n}_le_{q}.txt", rows, args.write)
        check_file(folder / f"M{n-1}_le_{q-1}.txt", binary(q), args.write)
        print(f"{q} x {n} and its binary projection match the construction")


if __name__ == "__main__":
    main()
