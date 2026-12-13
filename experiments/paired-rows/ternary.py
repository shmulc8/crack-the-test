#!/usr/bin/env python3
"""Build and check new sign seeds by prescribing the differences of row pairs."""
from argparse import ArgumentParser
from construct import HERE, pair, check_file
from check import project, require

SEEDS = {12: HERE / "seeds/beta_Q22_le_12.txt", 14: HERE / "seeds/beta_Q27_le_14.txt"}


def verify_sums(rows):
    sums = {(0,) * len(rows)}
    for j, col in enumerate(zip(*rows), 1):
        vector = ["-0+".index(x)-1 for x in col]
        sums |= {tuple(a+b for a, b in zip(s, vector)) for s in sums}
        require(len(sums) == 1 << j, "repeated subset sum")
    return len(sums)


def lift(left, delta):
    # At each paired position make the top/bottom signs have half-difference d.
    top = tuple(row + (delta[i].replace("0", "+") if i < len(delta)
                       else "+" * len(delta[0])) for i, row in enumerate(left))
    bottom = tuple(left[i] + "".join("-" if x == "+" else "+" for x in row)
                   for i, row in enumerate(delta))
    return top + bottom


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    D = (HERE.parent / "finite-bounds/ternary_6x14.txt").read_text().splitlines()
    require(len(D) == 6 and all(len(r) == 14 and set(r) <= set("0+-") for r in D),
            "invalid ternary seed")
    print(f"Ternary seed: {verify_sums(D)} distinct subset sums")
    two = pair(("+",), ("+",))
    four = pair(two, two)
    for q, A in ((12, pair(four, two)), (14, pair(four, four))):
        verify_sums(A)
        verify_sums(tuple(r.replace("1", "+") for r in project(A, 0)))
        W = lift(A, D)
        for i, row in enumerate(D):
            require(W[i][:len(A[0])] == W[len(A)+i][:len(A[0])], "bad left part")
            for j, c in enumerate(row, len(A[0])):
                require((W[i][j] == "+") - (W[len(A)+i][j] == "+") == "-0+".index(c)-1,
                        "incorrect half-difference")
        check_file(SEEDS[q], W, args.write)
        check_file(HERE / "seeds" / f"M{len(W[0])-1}_le_{q-1}.txt",
                   project(W, 0), args.write)
        print(f"Verified {q} x {len(W[0])} lift and binary projection")


if __name__ == "__main__":
    main()
