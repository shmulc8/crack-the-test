#!/usr/bin/env python3
"""Check the saved certificates independently of construct.py."""

import argparse
import json
import random
import subprocess
import tempfile
from functools import lru_cache
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
# Maximum n for each q in the shifted Lu–Ye Table 4 comparison, q=16..36.
BASE = (33, 34, 36, 38, 41, 43, 46, 49, 53, 55, 58, 61, 65, 68, 72, 76, 81,
        82, 84, 86, 89)
# Each entry gives the column count and the number of pairs, or zero at a leaf.
PLAN = {1: (1, 0), 2: (2, 1), 4: (5, 2), 8: (13, 4), 9: (15, 0),
        10: (18, 0), 11: (19, 0), 12: (21, 4), 13: (24, 0), 14: (26, 0),
        15: (29, 0), 16: (33, 8), 17: (35, 8), 18: (38, 9), 19: (41, 9),
        20: (45, 10), 21: (46, 10), 22: (48, 11), 23: (51, 10),
        25: (56, 12), 26: (60, 13), 27: (62, 13), 29: (69, 13),
        33: (83, 16), 34: (86, 17),
        35: (89, 17), 36: (93, 18)}


def require(ok, message):
    if not ok:
        raise ValueError(message)


def read(path):
    return tuple(row for row in path.read_text().splitlines() if not row.startswith("#"))


def project(w, j):
    # Flip columns to put + on top, then rows to put + down column j.
    normalized = tuple(tuple(c == t for c, t in zip(row, w[0])) for row in w)
    return tuple("".join(str(int(c != row[j])) for k, c in enumerate(row) if k != j)
                 for row in normalized[1:])


def make_checker(plan, exact):
    @lru_cache(None)
    def check(w):
        q = len(w)
        n, b = plan[q]
        require(all(len(r) == n and set(r) <= set("+-") for r in w), f"bad {q}x{n}")
        if not b:
            if q == 1:
                return 0
            exact(w)
            j = {9: 2, 10: 2, 13: 3}.get(q, 0)
            exact(project(w, j))
            return j

        a = q - b
        left, right = plan[a][0], plan[b][0]
        require(n == left + right + b - 1, "wrong split dimensions")
        # For each pair, inspect its actual half-difference. Unpaired rows
        # and common entries in the trailing block need no special pattern.
        sign = {"+": 1, "-": -1}
        child = []
        for i in range(b):
            diff = [(sign[x] - sign[y]) // 2 for x, y in zip(w[i], w[a + i])]
            require(not any(diff[:left]), "left block differs in a row pair")
            middle = diff[left:left + right]
            require(all(middle), "right child is not a sign matrix")
            child.append("".join("+" if v == 1 else "-" for v in middle))
            require(diff[left + right:] == [int(i == j) for j in range(b - 1)],
                    "bad identity block")
        check(tuple(child))
        return check(tuple(row[:left] for row in w[:a]))

    return check


def check_all(exact):
    check = make_checker(PLAN, exact)
    source = read(ROOT / "matrices/beta_Q24_le_13.txt")
    require(project(source, check(source)) == read(ROOT / "matrices/M23_le_12.txt"),
            "M(23) projection mismatch")
    metadata = json.loads((ROOT / "results.json").read_text())
    endpoints = metadata["paired_rows"]["endpoints"]
    expected = [{"q": q, "n": n, "baseline_max_n": BASE[q - 16]}
                for q, (n, _) in PLAN.items() if q > 16]
    require(endpoints == expected, "results.json disagrees with the checked bounds")
    require(metadata["coin_weighing"]["M(23)"]["upper_bound"] == 12, "bad M(23) bound")
    improved = []
    for q, (n, _) in PLAN.items():
        if q <= 16:
            continue
        w = read(HERE / "certificates" / f"beta_Q{n}_le_{q}.txt")
        require(len(w) == q, "wrong row count")
        binary = read(HERE / "certificates" / f"M{n-1}_le_{q-1}.txt")
        require(project(w, check(w)) == binary, f"binary certificate mismatch for q={q}")
        improved.extend(range(BASE[q - 16] + 1, n + 1))
    require(len(set(improved)) == 30 and len(improved) == 32,
            "comparison count changed")
    print("Verified 15 sign/binary pairs, including Q18, and M(23) <= 12.")
    print("Improved dimensions against shifted Table 4:", *sorted(set(improved)))


def controls(exact):
    rng = random.Random(42)
    for alphabet in ("01", "+-"):
        for n in range(1, 9):
            for q in range(1, 6):
                rows = tuple("".join(rng.choices(alphabet, k=n)) for _ in range(q))
                cols = list(zip(*rows))
                sums = {(0,) * q}
                for col in cols:
                    v = [1 if c in "1+" else 0 if c == "0" else -1 for c in col]
                    sums |= {tuple(a + b for a, b in zip(s, v)) for s in sums}
                exact(rows, 0 if len(sums) == 2**n else 1)
    for rows in ((), ("++", "+"), ("+-0",), ("01", "0X"), ("+" * 64,)):
        exact(rows, 2)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("verifier", type=Path, help="compiled Rust verifier executable")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as folder:
        path = Path(folder) / "matrix.txt"

        def exact(rows, expected=0):
            path.write_text("".join(r + "\n" for r in rows))
            result = subprocess.run([args.verifier.resolve(), path], capture_output=True, text=True)
            require(result.returncode == expected,
                    f"expected status {expected} for {rows}: {result.stdout} {result.stderr}")

        controls(exact)
        check_all(exact)


if __name__ == "__main__":
    main()
