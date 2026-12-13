#!/usr/bin/env python3
"""A sign-dependent change of measure excluding 12 x 29 detecting matrices."""
from functools import lru_cache
from itertools import combinations_with_replacement
from math import factorial, isqrt

from fourier import BITS, UNIT, ONE, log_cos_sq, log_lower, cos_interval

P = 32
Q = 12
N = 29
SCALE = 1 << 80


def radicals():
    # Lower bounds on 2^(1/2), 2^(1/4), ... in units of 1/SCALE.
    x = 2 * SCALE
    for _ in range(BITS):
        x = isqrt(x * SCALE)
        yield x


ROOTS = tuple(radicals())


def exp_lower(z):
    """Floor downward at each operation. Result <= SCALE * 2^(z/UNIT)."""
    whole, frac = divmod(z, UNIT)
    if whole < -80:
        return 0
    x = SCALE
    for i, root in enumerate(ROOTS):
        if frac & (UNIT >> (i + 1)):
            x = (x * root) // SCALE
    return x << whole if whole >= 0 else x >> -whole


def exp_upper(z):
    """Upper bound in units of SCALE by reciprocating a positive lower bound."""
    den = exp_lower(-z)
    if den <= 0:
        raise ValueError("reciprocal underflow")
    return (SCALE*SCALE + den - 1) // den


def log_error():
    """Largest certified upward correction to a rounded log, in units of UNIT."""
    errors = []
    for i in range(1, P, 2):
        _, hi = cos_interval(i, P)
        upper = -log_lower(2 * ONE, ONE + hi)
        errors.append(upper - log_cos_sq(i, P))
    return max(errors)


@lru_cache(512)
def signed_sums(xs):
    """Multiplicity of each sum of independently signed magnitudes."""
    if not xs:
        return ((0, 1),)
    d = {}
    x = xs[-1]
    for a, count in signed_sums(xs[:-1]):
        for y in (a + x, a - x):
            d[y] = d.get(y, 0) + count
    return tuple(d.items())


def gain(cross, mass, radius, variance):
    # Maximize b*u - variance*u^2 on 0 <= u <= 1/radius,
    # where b = abs(cross)/(UNIT * mass). Return units of UNIT.
    if radius == 0:
        return 0
    b = abs(cross)
    if b * radius <= 2 * variance * mass * UNIT:
        return b*b // (4 * variance * mass*mass * UNIT)
    return (b*radius - variance*mass*UNIT) // (mass*radius*radius)


def certificate():
    log = {i: log_cos_sq(i, P) for i in range(-191, 225, 2)}
    error = log_error()
    mass = 1 << (Q - 1)
    base = tilted = boxes = orbits = 0
    for odds in combinations_with_replacement(range(1, P//2, 2), Q - 1):
        perm = factorial(Q - 1)
        for x in set(odds):
            perm //= factorial(odds.count(x))
        for even in range(0, P//2 + 1, 2):
            # The even coordinate has one representative at either endpoint,
            # two in the interior, modulo P (in doubled coordinates).
            count = perm * mass * (1 if even in (0, P//2) else 2)
            boxes += count
            orbits += 1
            if even > odds[-1]:
                t, rest = even, odds
            else:
                t, rest = odds[-1], odds[:-1] + (even,)
            radius, variance = sum(rest), sum(x*x for x in rest)
            sums = signed_sums(rest)
            for offset in (0, P):
                mean = cross = 0
                for a, mult in sums:
                    w = mult * log[t + offset + a]
                    mean += w
                    cross += a * w
                z = (N * mean) // mass
                # Upper-bound the optimum of every matrix-independent test.
                upper_z = -((-N * mean) // mass) + N * error
                base += count * exp_upper(upper_z)
                tilted += count * exp_lower(z + gain(cross, mass, radius, variance))
    if boxes != (P // 2)**Q:
        raise ValueError("orbit multiplicities do not cover the grid")
    # Each offset has probability 1/2. Compare the lower bound with 2^-N.
    target = (2 * boxes * SCALE) >> N
    return orbits, base, tilted, target


if __name__ == "__main__":
    num, base, tilted, target = certificate()
    print(f"{num} orbits, fixed-law upper {base}, tilted sum {tilted}, target {target}")
    if not base < target < tilted:
        raise SystemExit("inconclusive")
    print("beta(Q_29) >= 13")
