#!/usr/bin/env python3
"""Verify the two-sided table, or print a construction at a requested size."""
import argparse
from pathlib import Path
import subprocess
import tempfile

import coupled
from verify import certificates
from fourier import UNIT, entropy_lower

HERE = Path(__file__).resolve().parent
from coupled import SEEDS, read, project, require
from check import BASE

LIMIT = 1025
MAX_ROWS = 256


def comparisons(plan):
    classical = {1: 1}
    balanced = {1: 1}
    sign_only = {1: 1}
    for q in range(2, MAX_ROWS + 1):
        classical[q] = classical[q-1] + (q-1).bit_count()
        best = max(sign_only[q-b]+sign_only[b]+b-1 for b in range(1, q//2+1))
        if q in SEEDS:
            best = max(best, len(read(SEEDS[q])[0]))
        sign_only[q] = best
        # Give the balanced baseline the entire improved sign table through 36.
        b = q//2
        balanced[q] = (plan[q][0] if q <= 36 else
                       max(classical[q], balanced[q-1]+1,
                           balanced[q-b]+balanced[b]+b-1))
    return classical, balanced, sign_only


def verify_matrices(plan, tern, build, delta, verifier):
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "leaf.txt"

        def exact(rows):
            path.write_text("\n".join(rows) + "\n")
            subprocess.run([verifier.resolve(), path], check=True, stdout=subprocess.DEVNULL)

        coupled.verify(plan, tern, build, delta, exact)


def inverse(capacity, n):
    return next(q for q, size in capacity.items() if size >= n)


def table(plan):
    classical, balanced, sign_only = comparisons(plan)
    lower = certificates()
    caps = {q: n for q, (n, _) in plan.items()}
    shifted = sorted({n for q, base in enumerate(BASE, 16)
                      for n in range(base+1, caps[q]+1)})
    require(len(shifted) == 41, "shifted comparison changed")
    print("Strict improvements over shifted Table 4:", len(shifted), shifted)
    lift_gains = 0
    lines = ["n,beta_lower,beta_upper,classical_upper,balanced_upper,sign_split_upper"]
    gains = [0, 0]
    entropy_gains = 0
    for n in range(16, LIMIT + 1):
        # The exhaustive 9x16 exclusion in ../q16 gives the floor of ten.
        lo = max([10] + [q + 1 for q, threshold in lower if threshold <= n])
        hi = inverse(caps, n)
        old, even = inverse(classical, n), inverse(balanced, n)
        require(lo <= hi <= even <= old, f"inconsistent bounds for n={n}")
        # Certify that the parity entropy inequality still permits lo-1
        # rows, even when the entropy on its RHS is rounded down.
        if lo > 9 and (lo - 1) * (entropy_lower(n) - UNIT) >= (n - 1) * UNIT:
            entropy_gains += 1
        if n >= 94:
            gains[0] += int(hi < old)
            gains[1] += int(hi < even)
        previous = inverse(sign_only, n)
        require(hi <= previous, "lift lost an existing result")
        lift_gains += int(hi < previous)
        lines.append(f"{n},{lo},{hi},{old},{even},{previous}")
    require(gains == [835, 340] and lift_gains == 707 and entropy_gains == 1003,
            "comparison counts changed")
    print(f"{lift_gains} gains over optimized splits without the ternary lifts.")
    print(f"{entropy_gains} dimensions strictly improve on parity entropy and the floor of 9.")
    print(f"Verified {len(lower)} Fourier witnesses and {len(plan)} row counts.")
    print(f"n=94..{LIMIT}: {gains[0]} gains over G(q)+1, {gains[1]} over balanced splits.")
    return "\n".join(lines) + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--verifier", type=Path, help="compiled Rust verifier for table checks")
    parser.add_argument("--write", action="store_true", help="regenerate bounds.csv after verification")
    parser.add_argument("--matrix", type=int, help="print a sign matrix for n questions")
    parser.add_argument("--weigh", type=int, help="print a binary matrix for n coins")
    args = parser.parse_args()
    plan, tern = coupled.plans(MAX_ROWS)
    build, delta = coupled.builder(plan, tern)
    if args.matrix is not None or args.weigh is not None:
        binary = args.weigh is not None
        if (binary and args.matrix is not None) or args.write:
            parser.error("choose one output mode")
        n = args.weigh if binary else args.matrix
        if not 16 <= n + int(binary) <= LIMIT:
            parser.error("supported range: 16..1025 questions or 15..1024 coins")
        q = inverse({i: v[0] for i, v in plan.items()}, n + int(binary))
        w, pivot = build(q)
        rows = project(w, pivot) if binary else w
        print("\n".join(row[:n] for row in rows))
        return
    if args.verifier is None:
        parser.error("table checks require --verifier")
    verify_matrices(plan, tern, build, delta, args.verifier)
    text = table(plan)
    destination = HERE / "bounds.csv"
    if args.write:
        destination.write_text(text)
    require(destination.read_text() == text, "bounds.csv differs from checked results")


if __name__ == "__main__":
    main()
