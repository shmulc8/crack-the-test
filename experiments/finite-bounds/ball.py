#!/usr/bin/env python3
"""Rational lower bounds on the torus collision integral via projected spheres."""
from fractions import Fraction as F
from math import factorial, prod

# (rows, columns, ambient sphere dimension, radius in millionths)
CASES = ((59, 224, 376, 852503), (111, 481, 814, 864307),
         (150, 688, 1364, 938940), (161, 748, 1360, 899911),
         (185, 881, 1531, 881137))
S = 1 << 100


def log_unit(x):
    """Enclose ln(x) on [1,2] with error < 1/S by the atanh series."""
    if not 1 <= x <= 2:
        raise ValueError("bad log reduction")
    z = (x - 1) / (x + 1)
    # Tail <= 2*(1/3)^81 / (1-1/9) < 1/S.
    return 2 * sum(z**i / i for i in range(1, 81, 2))


LN2 = log_unit(F(2))


def term(c, x):
    """Lower bound c ln x. Range reduction leaves only a short rational."""
    if x < 1:
        return term(-c, 1 / x)
    e = x.numerator.bit_length() - x.denominator.bit_length()
    if x < 1 << e:
        e -= 1
    # Truncate the mantissa. ln is 1-Lipschitz on [1,2].
    y = F((x * S) // (1 << e), S)
    lo = e * LN2 + log_unit(y)
    return c * (lo if c >= 0 else lo + F(e + 2, S))


def gamma_parts(d):
    """Gamma(d/2) = c*pi^(r/2), psi(d/2) = h - EulerGamma - 2*r ln 2."""
    r = d % 2
    c, h = F(1), F(0)
    for i in range(2 - r, d, 2):
        c *= F(i, 2)
        h += F(2, i)
    return c, h, r


def characteristic(q, D, radius, k):
    """Bound E cos(2k*radius*sqrt(q)*U) for U a unit sphere coordinate."""
    # Hypergeometric series with successive ratios -a/(b*j*(D+2*j-2)).
    x = 2 * q * (k * radius)**2
    a, b = x.numerator, x.denominator
    num = den = power = 1
    j = 0
    while True:
        j += 1
        z = b * j * (D + 2*j - 2)
        power *= -a
        num = z*num + power
        den *= z
        if z > a and abs(power)*S < den:
            # Alternating tail of magnitude below 1/S.
            return F(num*S // den, S)


def margin(q, n, D, r, K=48, j=8):
    """Return a lower bound on ln(2^n times the collision probability)."""
    R = F(r, 10**6)
    if not (q >= 2 and n > 0 and 0 < R <= 1 and D > max(q+2, 4*j+3)
            and K > 0 and j > 0):
        raise ValueError("unsupported sphere or truncation")
    a, b = F(q, 2), F(D - q, 2)
    cb, hb, rb = gamma_parts(D-q)
    cd, hd, rd = gamma_parts(D)
    # pi < 355/113. Its coefficient below is negative.
    result = (term(q - 1 - n - 2*(b-1)*(rd-rb), F(2))
              + term(-a + F(rb-rd, 2), F(355, 113))
              + term(q, R) + term(1, cb/cd) + (b-1)*(hd-hb))
    for k in range(1, K+1):
        u = characteristic(q, D, R, k)
        result += F(2*n, k) * ((-1)**(k+1)*u - F(2, S))
    # Integrate by parts 2j times and use the integral test.
    A = F(factorial(2*j), factorial(j)) * prod(D-2*i for i in range(1, j+1))
    result -= n*A / (j*(4*q*R*R*K*K)**j)
    return result


def verify():
    for case in CASES:
        gap = margin(*case)
        if gap <= 0:
            raise ValueError(f"inconclusive sphere bound at {case}")
        yield case[0], case[1], (gap*10**6)//1


if __name__ == "__main__":
    for q, n, micro in verify():
        print(f"beta(Q_{n}) >= {q+1} (natural-log gap >= {micro}/1000000)")
