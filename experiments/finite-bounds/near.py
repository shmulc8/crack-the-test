#!/usr/bin/env python3
"""Audit the nine-row near miss. It is deliberately NOT a detecting matrix."""
import argparse
from collections import Counter
import json
import re
from zipfile import ZipFile
from itertools import product
from pathlib import Path

HERE = Path(__file__).resolve().parent


def columns(path):
    rows = [s for s in path.read_text().splitlines() if not s.startswith("#")]
    if len(rows) != 9 or len({len(s) for s in rows}) != 1 or any(set(s) - set("+-") for s in rows):
        raise ValueError("invalid sign matrix")
    return [tuple(1 if x == "+" else -1 for x in col) for col in zip(*rows)]


def packed(v):
    # Base 64 is larger than the largest possible absolute difference
    # in any coordinate. Thus integer equality is vector equality.
    return sum(x << (6 * i) for i, x in enumerate(v))


def ternary(cols):
    sums = [0]
    for c in cols:
        sums = sums + [v + c for v in sums] + [v - c for v in sums]
    return Counter(sums)


def extensions(cols):
    """Count kernel vectors for every new column, modulo column sign."""
    opts = {packed((1,) + tail) for tail in product((-1, 1), repeat=8)}
    base = [packed(c) for c in cols]
    opts -= {x * c[0] for x, c in zip(base, cols)}
    left, right = ternary(base[:7]), ternary(base[7:])

    def ways(goal):
        return sum(count * right.get(goal - x, 0) for x, count in left.items())

    if len(opts) != 241 or ways(0) != 1:
        raise ValueError("expected a detecting 9x15 base")
    return {x: 2 * ways(x) for x in opts}


def audit(cols, expected, label):
    if len(cols) != 16 or len({packed(c) * c[0] for c in cols}) != 16:
        raise ValueError("need 16 columns distinct up to sign")
    sums = [0]
    for c in map(packed, cols):
        sums += [x + c for x in sums]
    fibers = Counter(Counter(sums).values())
    left, right = ternary(map(packed, cols[:8])), ternary(map(packed, cols[8:]))
    kernels = sum(c * right.get(-x, 0) for x, c in left.items()) - 1
    pairs = sum(k * (k-1) // 2 * v for k, v in fibers.items())
    if (kernels, fibers) != expected:
        raise ValueError(f"{label}: unexpected counts {kernels}, {fibers}")
    print(f"{label}: {kernels} nonzero kernel vectors, {pairs} unordered collisions, "
          f"{fibers[1]} unique keys out of 65536.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jung-archive", type=Path, help="optional Zenodo 24978843 ZIP")
    archive = parser.parse_args().jung_archive
    if archive:
        with ZipFile(archive) as z:
            paths = [name for name in z.namelist() if re.fullmatch(
                r"informatica-metric-dim-q16-1\.0\.\d+/witnesses/witnesses_metric_dim_q16\.json", name)]
            if len(paths) != 1:
                raise ValueError("expected one Jung witness file")
            path = paths[0]
            witness = json.loads(z.read(path))["near_miss_9x16_err6"]["rows"]
        if len(witness) != 9 or any(len(r) != 16 or set(r) - {-1, 1} for r in witness):
            raise ValueError("invalid archived matrix")
        audit(list(zip(*witness)), (6, {1: 50176, 2: 6144, 3: 1024}), "Jung")
    cols = columns(HERE / "near_Q16_9.txt")
    audit(cols, (2, {1: 57344, 2: 4096}), "Kernel objective")
    audit(columns(HERE / "near_Q16_pairs.txt"), (20, {1: 64640, 2: 448}), "Pair objective")
    # The only relation uses columns 2, 3, 11, 16 (one-based).
    if any(a + b != c + d for a, b, c, d in zip(*(cols[i] for i in (1, 2, 10, 15)))):
        raise ValueError("advertised collision missing")
    original = columns(HERE.parents[1] / "matrices/beta_Q15_le_9.txt")
    old = extensions(original)
    new = extensions(cols[:-1])
    if min(old.values()) != 8 or min(new.values()) != 2 or new[packed(cols[-1]) * cols[-1][0]] != 2:
        raise ValueError("unexpected extension minimum")
    print("Both near misses fail detection.")
    print("Minimum nonzero kernel counts over 241 extensions each: original 8, new base 2.")


if __name__ == "__main__":
    main()
