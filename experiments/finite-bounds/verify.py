#!/usr/bin/env python3
"""Recompute the paper's lower bounds and all exact comparison counts."""
import csv
from fractions import Fraction as F
from math import factorial
from pathlib import Path

import ball
import lift
import fourier
import orbit
import ellipsoid
import harmonic


def check(condition, message):
    if not condition:
        raise ValueError(message)


def certificates():
    product = list(fourier.verify())
    check(len(product) == 202, "incomplete product witnesses")
    with Path(__file__).with_name("witnesses.csv").open() as f:
        rows = {tuple(map(int, row)) for row in list(csv.reader(f))[1:]}
    check({(9, 20, 32, 8, 1), (10, 23, 32, 7, 1), (11, 26, 32, 6, 1),
           (29, 93, 128, 29, 28)} <= rows, "missing product case in paper")
    spheres = list(ball.verify())
    check(spheres == [(59, 224, 3725), (111, 481, 1609), (150, 688, 4318),
                      (161, 748, 3337), (185, 881, 2704)], "sphere comparison changed")
    groups, base, tilted, target = orbit.certificate()
    check((groups, base, tilted, target) ==
          (286416, 1254783298751620059756836943872, 1272274657273988948898106189824,
           1267650600228229401496703205376) and base < target < tilted,
          "sign orbit comparison changed")
    # Complementation acts without fixed unordered pairs at odd width.
    pairs = ((tilted-target) * (1 << (orbit.N-1)) + target-1) // target
    check((orbit.N, pairs, pairs+pairs%2) == (29, 979183, 979184),
          "unresolved-pair count changed")
    print("At least 979184 unresolved unordered pairs at 12 x 29.")
    deformed = list(ellipsoid.verify())
    quartic = list(harmonic.verify())
    check(deformed == [(12,29,8925), (21,61,11599), (62,238,17637),
                       (90,374,333), (140,634,6583)], "ellipsoid certificates changed")
    check(quartic == [(89,369,824), (91,379,104), (128,570,12697),
                      (159,737,2362), (169,792,3225), (190,909,1558)],
          "harmonic certificates changed")
    # A truncated exponential series gives a lower bound at positive x.
    x = F(deformed[0][2], 10**6)
    new_pairs = 2**28*sum(x**k/factorial(k) for k in range(1, 7))
    check(2406509 < new_pairs < 2406510, "ellipsoid pair count changed")
    print("At least 2406510 unresolved unordered pairs at 12 x 29 by deformation.")
    # Entries are (excluded row count, first excluded width).
    return [(q, n) for q, n, _ in product + spheres + deformed + quartic] + [(orbit.Q, orbit.N)]


if __name__ == "__main__":
    lift.verify()
    tests = certificates()
    lower = {n: max(q+1 for q, w in tests if w <= n) for n in range(20, 1026)}
    for n, value in [(20, 10), (24, 11), (26, 12), (29, 13), (93, 30), (224, 60),
                     (61, 22), (238, 63), (369, 90), (374, 91), (481, 112), (570, 129),
                     (379, 92), (634, 141), (688, 151), (737, 160),
                     (792, 170), (748, 162), (881, 186), (909, 191)]:
        check(lower[n] == value, f"unexpected result at n={n}")
        print(f"beta(Q_{n}) >= {value}")
    # In the submission bundle, check every reference lower bound against
    # the freshly evaluated Fourier witnesses before counting improvements.
    ref = Path(__file__).resolve().parent.parent
    for folder in ("entropy", "column-entropy"):
        snapshot = ref / folder / "reference.csv"
        if snapshot.exists():
            rows = csv.DictReader(snapshot.read_text().splitlines())
            baseline = {int(x["n"]): int(x["beta_lower"]) for x in rows if int(x["n"])>=20}
            check(baseline == lower, "sequential comparison baseline differs")
            print("All 1006 Fourier reference bounds reproduced.")
            break
    gains = sum((value-1)*(fourier.entropy_lower(n)-fourier.UNIT) >= (n-1)*fourier.UNIT
                for n, value in lower.items())
    check(gains == 999, "entropy comparison changed")
    print(f"{len(tests)} certificates verified. Strict parity-entropy gains in "
          f"{gains} of {len(lower)} dimensions.")
