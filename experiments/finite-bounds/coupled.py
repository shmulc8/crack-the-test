"""Optimize and verify coupled sign and ternary constructions."""
from functools import lru_cache
from pathlib import Path
import sys

import lift

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "paired-rows"))
from construct import ALL_SEEDS, NEW_SEEDS, SEEDS, read
from check import project, require


def plans(limit):
    # Each entry is (width, split), where -1 is a ternary seed, 0 is a
    # sign seed or its parity extension and b>0 gives the right child size.
    sign = {1: (1, 0)}
    tern = {1: (1, 0)}
    for q in range(2, limit + 1):
        splits = range(1, q//2+1)
        candidate = max((sign[q-b][0] + tern[b][0], b) for b in splits)
        if q in ALL_SEEDS:
            candidate = max(candidate, (len(read(ALL_SEEDS[q])[0]), 0))
        sign[q] = candidate
        tern[q] = max([(candidate[0]+q-1, 0)] +
                      [(tern[q-b][0]+tern[b][0]+b, b) for b in splits])
        if q in (5, 6):
            tern[q] = max(tern[q], (len(lift.seed(q)[0]), -1))
    return sign, tern


def identity(i, n):
    return ''.join('+' if i == j else '0' for j in range(n))


def builder(sign, tern):
    @lru_cache(None)
    def build(q):
        if q == 1:
            return ("+",), 0
        _, b = sign[q]
        if not b:
            return read(ALL_SEEDS[q]), {9: 2, 10: 2, 13: 3}.get(q, 0)
        left, pivot = build(q-b)
        return lift.lift(left, delta(b)), pivot

    @lru_cache(None)
    def delta(q):
        _, b = tern[q]
        if b == -1:
            return lift.seed(q)
        if not b:
            return tuple(row+identity(i, q-1) for i, row in enumerate(build(q)[0]))
        A, B = delta(q-b), delta(b)
        zeros = '0' * len(B[0])
        top = tuple(row+(B[i] if i < b else zeros)+identity(i, b)
                    for i, row in enumerate(A))
        flip = str.maketrans('+-', '-+')
        return top + tuple(A[i]+r.translate(flip)+'0'*b for i, r in enumerate(B))

    return build, delta


def verify(sign, tern, build, delta, exact):
    """Check actual half-differences and children, starting from the leaves."""
    for q, (n, b) in sign.items():
        W, pivot = build(q)
        require(len(W) == q and 0 <= pivot < n and
                all(len(r) == n and set(r) <= set('+-') for r in W), "bad sign shape")
        if b == 0:
            if q > 1:
                exact(W)
                exact(project(W, pivot))
        else:
            A, inherited = build(q-b)
            k = len(A[0])
            require(tuple(r[:k] for r in W) == A+A[:b] and inherited == pivot,
                    "invalid left block or pivot")
            observed = tuple(''.join('-0+'[(x == '+')-(y == '+')+1]
                                     for x, y in zip(W[i][k:], W[q-b+i][k:]))
                             for i in range(b))
            require(observed == delta(b), "incorrect sign lift")
        D = delta(q)
        m, t = tern[q]
        require(len(D) == q and all(len(r) == m and set(r) <= set('+-0') for r in D),
                "bad ternary shape")
        if t == -1:
            lift.distinct(D)
        elif not t:
            require(m == n+q-1 and tuple(r[:n] for r in D) == W,
                    "bad parity extension")
            for i, row in enumerate(D):
                require([j for j, x in enumerate(row[n:]) if x != '0'] ==
                        ([i] if i < q-1 else []), "bad parity column")
        else:
            L, R = delta(q-t), delta(t)
            k = len(L[0])
            require(m == k+len(R[0])+t and tuple(r[:k] for r in D) == L+L[:t],
                    "bad ternary left block")
            for i in range(t):
                diff = [('-0+'.index(x)-'-0+'.index(y))
                        for x, y in zip(D[i][k:], D[q-t+i][k:])]
                require(diff == [2*('-0+'.index(x)-1) for x in R[i]]
                        + [int(i == j) for j in range(t)], "bad ternary difference")
