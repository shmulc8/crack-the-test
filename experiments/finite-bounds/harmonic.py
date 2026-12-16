#!/usr/bin/env python3
"""Exact degree-four spherical harmonic certificates. See HARMONIC.md."""
from fractions import Fraction as F
from math import comb, factorial, isqrt, lcm, prod

from ball import term
from ellipsoid import distortion, gain, require

# q, n, D, radius in millionths, then rho, eigenvalue threshold,
# extra rank-one shrinkage and harmonic step, all in thousandths.
CASES = ((89, 369, 620, 858564, 150, 1330, 190, 39),
         (91, 379, 637, 858974, 190, 1313, 190, 43),
         (128, 570, 958, 862917, 140, 1370, 205, 40),
         (159, 737, 1238, 864915, 138, 1330, 195, 46),
         (169, 792, 1331, 865710, 0, 1300, 220, 50),
         (190, 909, 1527, 866632, 145, 1320, 190, 50))
SCALE = 1 << 1024


def series(q, D, r, rho, l, K=28, j=14, N=850):
    """Enclose the weighted Fourier sum U_{D,l}(1-y) on |y|<=rho.

    Return integer coefficients in y, an absolute error, and the multiplier
    for the coefficients. No multiplier applies to the error.
    """
    require(D > 4*j+3 and j > l >= 0 and K > 0 and N >= 2, "bad truncation")
    R = F(r, 10**6)
    deriv = F(factorial(2*j), factorial(j))*prod(D-2*i for i in range(1, j+1))
    tail = deriv/((j-l)*(4*q*R**2*(1-rho)*K*K)**(j-l))
    x = 2*q*R**2
    den = lcm(*range(1, K+1))
    weights = [2*(-1)**(k+1)*(den//k)*k**(2*l) for k in range(1, K+1)]
    squares = [k*k for k in range(1, K+1)]
    power = 1
    coeff = [0]*l
    for order in range(N+1):
        coeff.append((SCALE*power*sum(weights))//den)
        weights = [w*t for w, t in zip(weights, squares)]
        power *= -x.numerator
        den *= x.denominator*(order+1)*(D+2*order)
    require(x*(1+rho)*K*K < (N+2)*(D+2*N+2), "series tail not decreasing")
    rem = F(abs(power)*sum(map(abs, weights)), den)*(1+rho)**(N+1)
    p = []
    for a in reversed(coeff):
        p.append(0)
        for i in range(len(p)-1, 0, -1):
            p[i] -= p[i-1]
        p[0] += a
    error = tail + (2*x*(1+rho))**l*(rem+F(N+1, SCALE)*(1+rho)**N)
    return p, error, (2*x)**l/SCALE


def spread(p, rho):
    """Bound |sum p_i y^i| on |y|<=rho."""
    value = 0
    for a in reversed(p):
        value = abs(a) + rho*value
    return value


def constants(q, D, r, rho, Y):
    """Enclose the offset, mean weight and contraction cost in HARMONIC.md."""
    p, error, scale = series(q, D+8, r, rho, 0)
    q0, e0, s0 = series(q, D, r, rho, 0)
    require(scale == s0 and len(p) == len(q0), "incompatible polynomials")
    diff = [a-b for a, b in zip(p, q0)]
    shift = (diff[0]-rho*spread(diff[1:], rho))*scale-error-e0

    p, error, scale = series(q, D+8, r, rho, 2)
    require(p[2]+rho*spread(p[3:], rho) <= 0 and p[1] > 0, "bad affine bound")
    require((p[0]+p[1]*rho)*scale+error < 0, "nonpositive weight possible")
    weight = -(p[0]+p[1]*Y)*scale-error
    require(weight > 0, "mean weight inconclusive")

    cost = 0
    for l in range(1, 5):
        p, error, scale = series(q, D+8+2*l, r, rho, l)
        # The polynomial is divisible by 1-y. Synthetic division is exact.
        for i in range(1, len(p)):
            p[i] += p[i-1]
        require(p.pop() == 0, "polynomial division failed")
        upper = (((-1)**(l+1)*p[0]+rho*spread(p[1:], rho))*scale
                 + error/(1-rho))
        cost += max(0, upper)*F(comb(4, l), factorial(l)*prod(D+8+2*i for i in range(l)))
    return shift, weight, cost


def entropy_loss(q, n, B, c, rho):
    """Bound -ln(det(I-A))/2 for the actual ellipsoid chosen by gain()."""
    if not rho:
        return F(0)
    h = 1 if n % 2 else 2
    coeff = sum(rho**(i-2)/i for i in range(2, 24)) + rho**22/(24*(1-rho))

    def loss(u):
        if u < 2:
            return F(0)
        a = min(rho/(u-1), h*B/(2*c*(n+h*(u-2))+q*coeff))
        return a*a*u*(u-1)*coeff/2

    if h == 1:
        return loss(q)
    return max(loss(u)+loss(q-u) for u in range((q+1)//2, q+1))


def norm_bound(q, n, U, D, weight):
    """Lower bound on the L2 norm of the harmonic projection."""
    x = min(F(3, q+4), (U-1)/(n-1))
    const = F(3, (q+2)*(q+4))
    slope = 2*x-F(6, q+4)
    intercept = const-x*x
    diagonal = 1-F(6, q+4)+const
    factor = diagonal-intercept+slope*(U-1)
    require(factor >= 0 and slope <= 0, "incorrect tangent sign")
    value = n*weight**2*(factor+n*intercept)/(24*prod(D+2*i for i in range(4)))
    require(value > 0, "inconclusive norm bound")
    return F(isqrt((value*10**20)//1), 10**10)


def signed_correction(q, n, B, c, rho):
    """Use a fixed deformation and retain the cubic determinant term."""
    require(n % 4 == 3 and q > 2, "signed correction requires width 3 mod 4")
    a = rho/(q-1)
    K = q*(q-1)
    kappa = sum(rho**(i-2)/i for i in range(2, 24))+rho**22/(24*(1-rho))
    loss = a*a*K*kappa/2
    require(B-4*c*(q-2)*a-q*(q-2)*a*a/2 >= 0, "bad excess slope")
    return K*a*(B-c*a*(n-q+2))/q-loss+(2*q-3)*K*a**3/6, loss


def small_skew(q, D, r, rho, U, norm):
    """Bound the signed third moment by 1/2 using a tensor eigenvalue."""
    p, err, scale = series(q, D+8, r, rho, 2)
    max_weight = (-p[0]+rho*spread(p[1:], rho))*scale+err
    norm_sq = norm**2*24*prod(D+2*i for i in range(4))
    require(norm > 0 and max_weight > 0 and
            (15*4*max_weight*U/(q+4))**2 <= norm_sq/4, "skew too large")


def margins(q, n, D, r, rs, threshold, shrink, step):
    rho, limit, alpha, t = (F(a, 1000) for a in (rs, threshold, shrink, step))
    require(0 <= rho < 1 and 0 < alpha < 1 and limit >= 1 and t > 0 and n > 1,
            "bad harmonic parameters")
    # The envelope covers both the original and the rank-one-shrunk law.
    z, B, c = distortion(q, n, D, r, rho+alpha*(1-rho))
    signed = n % 4 == 3 and rho > 0
    if signed:
        delta, loss = signed_correction(q, n, B, c, rho)
        base = z + delta
    else:
        base = z + (gain(q, n, B, c, rho) if rho else 0)
        loss = entropy_loss(q, n, B, c, rho)
    linear = B-c*(2*rho+alpha*(1+rho))
    require(linear > 0, "bad rank-one slope")
    large = base+term(F(1, 2), 1-alpha)+alpha*linear*limit*n/q

    # If the average exceeds Y, the first ellipsoid alone gives 1/50 nat.
    Y = (F(1, 50)+loss-z+c*n*rho*rho)/(B*n) if rho else F(0)
    shift, weight, cost = constants(q, D, r, rho, Y)
    U = limit*n/((1-rho)*q)
    norm = norm_bound(q, n, U, D, weight)
    radial = F(D-q-2, 2)*sum(F(2, D+2*i) for i in range(4))
    penalty = cost*limit*n/q-n*shift-radial
    if signed:
        small_skew(q, D, r, rho, U, norm)
        extra = t/3 + 639*t*t/8
    else:
        extra = F(52, 3)*t
    improvement = (2*t*norm-t*t*(penalty+2+extra))/(1+t*t)
    return min(F(1, 50), large), base+improvement


def verify():
    for case in CASES:
        gaps = margins(*case)
        require(min(gaps) > 0, f"inconclusive at {case}")
        yield case[0], case[1], (min(gaps)*10**6)//1


if __name__ == "__main__":
    for q, n, micro in verify():
        print(f"beta(Q_{n}) >= {q+1} (natural-log gap >= {micro}/1000000)")
