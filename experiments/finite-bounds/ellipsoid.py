#!/usr/bin/env python3
"""Certify a Fourier lower bound by deforming the spherical test law.

All lower bounds are in nats. Parameters (q, n, D, 10^6 R, 1000 rho).
See ELLIPSOID.md for the matrix-independent estimates on the deformation.
"""
from fractions import Fraction as F
from math import factorial, lcm, prod

from ball import gamma_parts, term

CASES = ((12, 29, 57, 883907, 210),
         (21, 61, 108, 855078, 190),
         (62, 238, 399, 852700, 170),
         (90, 374, 628, 858431, 160),
         (140, 634, 1065, 863636, 157))


def require(test, message):
    if not test:
        raise ValueError(message)


def distortion(q, n, D, r, rho, K=22, j=10, N=600):
    """Return a baseline and the coefficients B,c in the lower bound B*y-c*y^2."""
    R = F(r, 10**6)
    require(q >= 2 and n > 0 and 0 < rho < 1 and 0 < R <= 1
            and (1+rho)*R**2 < F(9, 8), "unsupported support")
    require(min(K, j) >= 1 and N >= 2 and D > max(q+2, 4*j+3), "bad truncation")
    b = F(D-q, 2)
    cb, hb, rb = gamma_parts(D-q)
    cd, hd, rd = gamma_parts(D)
    # Entropy, translates, normalization and the -2 ln(2) in log cos^2.
    # Only the coefficient of ln(pi) needs to be negative.
    base = (term(q - 1 - n - 2*(b-1)*(rd-rb), F(2))
            + term(F(-q+rb-rd, 2), F(355, 113)) + term(q, R)
            + term(1, cb/cd) + (b-1)*(hd-hb))
    deriv = F(factorial(2*j), factorial(j))*prod(D-2*i for i in range(1, j+1))
    tail = deriv/(j*(4*q*R**2*(1-rho)*K*K)**j)

    # Form the Fourier sum as a lower polynomial in z=1-y >= 0.
    # At order l the weights are 2*(-1)^(k+1)*lcm(1..K)*k^(2l-1).
    scale = 1 << 1024
    x = 2*q*R**2
    den = lcm(*range(1, K+1))
    weights = [2*(-1)**(k+1)*(den//k) for k in range(1, K+1)]
    squares = [k*k for k in range(1, K+1)]
    power = 1
    coeff = []
    for order in range(N+1):
        coeff.append((scale*power*sum(weights))//den)
        weights = [w*t for w, t in zip(weights, squares)]
        power *= -x.numerator
        den *= x.denominator*(order+1)*(D+2*order)
    # For each k the terms from N+1 onward decrease in magnitude.
    require(x*(1+rho)*K*K < (N+2)*(D+2*N+2), "series tail not decreasing")
    rem = F(abs(power)*sum(map(abs, weights)), den)*(1+rho)**(N+1)

    # Translate z=1-y by integer Horner steps. Bound terms beyond y^2
    # by y^2 times the sum of absolute coefficients weighted by rho^(l-2).
    p = []
    for a in reversed(coeff):
        p.append(0)
        for i in range(len(p)-1, 0, -1):
            p[i] -= p[i-1]
        p[0] += a
    B = F(p[1], scale)
    extra = 0
    for a in reversed(p[3:]):
        extra = abs(a) + rho*extra
    c = F(-p[2]+rho*extra, scale)
    require(c > 0 and B > 0, "unexpected polynomial signs")
    return base + n*(F(p[0], scale)-rem-tail), B, c


def gain(q, n, B, c, rho):
    """Uniform improvement from odd, or twice-odd, inner products."""
    require(n % 4 != 0, "no forced nonzero pairs")
    h = 1 if n % 2 else 2
    # Upper bound on sum_{i>=2} rho^(i-2)/i, including its geometric tail.
    coeff = sum(rho**(i-2)/i for i in range(2, 24)) + rho**22/(24*(1-rho))

    def block(u):
        if u < 2:
            return F(0)
        penalty = 2*c*(n+h*(u-2)) + q*coeff
        alpha = min(rho/(u-1), h*B/penalty)
        require(B >= c*alpha*(u-2), "wrong sign on the unknown correlation sum")
        return u*(u-1)*alpha*(h*B-alpha*penalty/2)/q

    if h == 1:
        return block(q)
    return min(block(u)+block(q-u) for u in range((q+1)//2, q+1))


def margin(q, n, D, r, rs):
    rho = F(rs, 1000)
    z, B, c = distortion(q, n, D, r, rho)
    return z + gain(q, n, B, c, rho)


def verify():
    for case in CASES:
        gap = margin(*case)
        require(gap > 0, f"inconclusive at {case}")
        yield case[0], case[1], (gap*10**6)//1


if __name__ == "__main__":
    for q, n, micro in verify():
        print(f"beta(Q_{n}) >= {q+1} (natural-log gap >= {micro}/1000000)")
