#!/usr/bin/env python3
"""Self-contained verification of the ternary construction and small sign capacities."""
from pathlib import Path


def check(ok):
    if not ok:
        raise ValueError("failed lift certificate")


def exclude(q, n):
    # Normalize the first sign row to +. The remaining signs give a
    # (q-1)-bit column type. Complement rows to include zero. Among all
    # translations of a solution, a pair at minimum distance k can be made
    # 0, 2**k-1. Distance >= 3 would require n disjoint radius-one balls.
    check((q, n) in ((5, 7), (6, 9)))
    count = [0] * (n+1)
    # Encode each sign column as (1, bit_1, ..., bit_(q-1)) in base 10.
    # No carries in a sum of <=9 columns.
    values = [1 + sum(((x >> i) & 1)*10**(1+i) for i in range(q-1)) for x in range(1 << (q-1))]

    def visit(depth, choices, sums):
        count[depth] += 1
        if depth == n:
            raise ValueError("unexpected detector")
        for j, t in enumerate(choices):
            if len(choices)-j < n-depth:
                break
            new = {x+values[t] for x in sums}
            if sums.isdisjoint(new):
                visit(depth+1, [s for s in choices[j+1:] if (t ^ s).bit_count() >= k],
                      sums | new)

    for k in (1, 2):
        u = (1 << k)-1
        choices = [v for v in range(u+1, 1 << (q-1)) if min(v.bit_count(), (v ^ u).bit_count()) >= k]
        visit(2, choices, {0, values[0], values[u], values[0]+values[u]})
    return count


def sign_pair(A, B):
    b = len(B)
    return lift(A, tuple(row+''.join('+' if i == j else '0' for j in range(b-1))
                         for i, row in enumerate(B)))


def lift(A, D):
    check(len(A) >= len(D))
    return (tuple(r+(D[i].replace('0', '+') if i < len(D) else '+'*len(D[0]))
                  for i, r in enumerate(A))
            + tuple(A[i]+''.join('-' if x == '+' else '+' for x in row)
                    for i, row in enumerate(D)))


def distinct(rows):
    sums = {(0,) * len(rows)}
    for i, col in enumerate(zip(*rows)):
        vector = ['-0+'.index(c)-1 for c in col]
        sums |= {tuple(x+y for x, y in zip(s, vector)) for s in sums}
        check(len(sums) == 1 << (i+1))


def seed(q):
    n = {5: 11, 6: 14}[q]
    rows = tuple(Path(__file__).with_name(f'ternary_{q}x{n}.txt').read_text().splitlines())
    check(len(rows) == q and all(len(r) == n and set(r) <= set("+-0") for r in rows))
    return rows


def verify():
    D = seed(6)
    distinct(seed(5))
    check(len(D) == 6 and all(len(r) == 14 for r in D))
    distinct(D)
    C = sign_pair(('+',), ('+',))
    H = sign_pair(C, C)
    for A, width in ((sign_pair(H, C), 22), (sign_pair(H, H), 27)):
        distinct(A)
        W = lift(A, D)
        check(len(W) == len(A)+6 and all(len(r) == width for r in W))
        for i, row in enumerate(D):
            check(W[i][:-14] == W[len(A)+i][:-14])
            check(all((x=='+')-(y=='+') == '-0+'.index(z)-1
                      for x, y, z in zip(W[i][-14:], W[len(A)+i][-14:], row)))
    for q, n in ((5, 7), (6, 9)):
        print(f"{q}x{n} exclusion, prefix counts:", exclude(q, n))
    print("Verified 6x14 ternary seed and sign lifts to 12x22 and 14x27.")


if __name__ == "__main__":
    verify()
