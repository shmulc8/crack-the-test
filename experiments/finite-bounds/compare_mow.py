#!/usr/bin/env python3
"""Recompute construction baselines from Mow (2009), pp. 94-97.

This is an audit of numerical rules and certificates, not an extremal
bound on all detecting matrices. Run in the repository, not the paper archive.
"""
from csv import DictReader
from pathlib import Path

import coupled
from check import BASE, require
from construct import SEEDS, read
from lift import seed, distinct

HERE = Path(__file__).resolve().parent
LIMIT = 256


def capacities(sign_leaves, ternary_leaves):
    # Mow Theorems 8, 5 and 9, without the implementation's choice of splits.
    S, T = {1: 1}, {1: 1}
    for q in range(2, LIMIT + 1):
        S[q] = sign_leaves.get(q, 0)
        T[q] = ternary_leaves.get(q, 0)
        for a in range(q-1, (q-1)//2, -1):
            b = q-a
            S[q] = max(S[q], S[a]+T[b])
            T[q] = max(T[q], T[a]+T[b]+b)
        T[q] = max(T[q], S[q]+q-1)
    return S, T


def classical():
    # Verify the size envelopes of the other numerical rules over this range.
    B = [0]
    for x in range(LIMIT+1):
        B.append(B[-1]+x.bit_count())
    C = [B[q+1] for q in range(LIMIT+1)]  # 0/1
    S = [B[q]+1 for q in range(LIMIT+1)]  # +/-1
    T = [B[q]+q for q in range(LIMIT+1)]  # 0, +/-1
    for a in range(1, LIMIT+1):
        require(C[a] <= T[a] and S[a]+a-1 == T[a], "alphabet conversion")
        require(C[a-1]+1 == S[a], "Theorem 7")
        if 2*a-1 <= LIMIT:
            # The zero row is padding for the (a-1)-row binary argument.
            require(C[a-1]+T[a] == C[2*a-1], "Theorem 2")
        for k in range(2, LIMIT//a+1):
            require(k*T[a]+(k-1)*a <= T[k*a], "Theorem 1")
        for b in range(1, min(a, LIMIT-a)+1):
            q = a+b
            require(B[a]+B[b]+b <= B[q], "digit-sum inequality")
            require(S[a]+S[b]+b-1 <= S[q], "Theorems 3 and 10")
            require(T[a]+T[b]+b <= T[q], "Theorem 5")
            require(C[a]+T[b] <= C[q], "Theorem 6")
            require(S[a]+T[b] <= S[q], "Theorem 8")
            if q < LIMIT:
                require(C[a]+C[b]+b+1 <= C[q+1], "Theorems 4 and 11")
    return {q: S[q] for q in range(1, LIMIT+1)}, {q: T[q] for q in range(1, LIMIT+1)}


def shifted(S):
    # Lu and Ye, Table 4, Psi rows for n=29..93, followed by the shift
    # beta(Q_{n+1}) <= Psi(Q_n). The inverse comparison also handles ties.
    psi = [16,16,16,16,17,18,18,19,19,20,20,20,21,
           21,22,22,22,23,23,23,24,24,24,24,25,25,
           26,26,26,27,27,27,28,28,28,28,29,29,29,
           30,30,30,30,31,31,31,31,32,32,32,32,32,
           33,34,34,35,35,36,36,36,37,37,38,38,38]
    require(len(psi) == 65, "incomplete Table 4")
    for q, base in enumerate(BASE, 16):
        require(max(n for n, v in enumerate(psi, 30) if v <= q) == base, "shift")
    return {n for n, v in enumerate(psi, 30) if S[v-1] >= n}


def main():
    original = {q: len(read(f)[0]) for q, f in SEEDS.items()}
    additional_sign = {q: len(read(f)[0]) for q, f in coupled.NEW_SEEDS.items()}
    new = {q: len(seed(q)[0]) for q in (5, 6)}
    for q in new:
        distinct(seed(q))
    require(capacities({}, {}) == classical(), "classical closure mismatch")
    s0, t0 = classical()
    print("Classical ternary widths at 5,6:", t0[5], t0[6])
    print("Classical sign widths at 12,14:", s0[12], s0[14])
    for name, signs, leaves, partial, count in (
        ("classical", {}, {}, 0, 0), ("9x15 only", {9: 15}, {}, 16, 17),
        ("other sign seeds", original, {}, 27, 28),
        ("plus 5x11", original, {5: 11}, 29, 30),
        ("plus 6x14", original, {6: 14}, 37, 38),
        ("two ternary seeds alone", {}, new, 35, 36),
        ("plus 10x18", original | additional_sign, {}, 30, 31),
        ("previous combined snapshot", original, new, 40, 41),
        ("all", original | additional_sign, new, 41, 42)):
        S, T = capacities(signs, leaves)
        wins = shifted(S)
        require(len(wins) == count and len(wins-{94}) == partial, name)
        print(f"{name}: {partial} gains through Q93, {count} on the full shifted Table 4")
    plan, ternary = coupled.plans(LIMIT)
    signs_all, tern_all = capacities(original | additional_sign, new)
    require(all(signs_all[q] == plan[q][0] and tern_all[q] == ternary[q][0] for q in signs_all), "DP")
    baseline, _ = capacities(original, {})
    current_sign, _ = capacities(original | additional_sign, {})
    previous, _ = capacities(original, new)
    require(shifted(S)-shifted(current_sign) == {49,52,54,55,57,58,61,63,66,67,73},
            "wrong gains from ternary leaves")
    require(shifted(S)-shifted(previous) == {41}, "wrong gain from width eighteen")
    def improved_over(old):
        return {n for n in range(16,1026)
                if min(q for q in S if S[q]>=n) < min(q for q in old if old[q]>=n)}
    require(len(improved_over(current_sign)) == 567, "current sign comparison")
    require(len(improved_over(previous)) == 31, "previous combined comparison")
    newly = shifted(S)-shifted(baseline)
    other = shifted(baseline)-shifted(S)
    require(len(newly) == 14 and not other, "unexpected overlap")
    print("New crossings:", sorted(newly))
    better = set()
    with (HERE / "bounds.csv").open() as f:
        for n, row in enumerate(DictReader(f), 16):
            require(int(row["n"]) == n, "missing row")
            old, now = (min(q for q in A if A[q] >= n) for A in (baseline, S))
            require(int(row["beta_upper"]) == now, "combined upper")
            require(int(row["sign_split_upper"]) == old, "prior upper")
            if now < old:
                better.add(n)
    require(n == 1025 and len(better) == 707, "comparison count")
    require(better & shifted(baseline) == {44, 45, 56}, "tie handling")
    print("Further improvements among existing crossings:", sorted(better & shifted(baseline)))
    print("All gains through 93 over the original sign seeds:",
          sorted(i for i in better if i <= 93))


if __name__ == "__main__":
    main()
