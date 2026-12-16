"""Verify the cosh majorants for the clipped entropy remainder."""

if not __debug__:
    raise RuntimeError("Enable assertions")
from fractions import Fraction as F
from math import factorial as fac


def expup(z):
    assert 0 <= z <= 3
    return sum(z**j / fac(j) for j in range(21)) + 2 * z**21 / fac(21)


def g(x):
    if x <= 1:
        return sum(
            x ** (2 * j) / (2 * j * (2 * j - 1)) for j in range(2, 15)
        ) + x**30 * (
            F(6932, 10000) - sum(F(1, 2 * j * (2 * j - 1)) for j in range(1, 15))
        )
    return F(1932, 10000) + F(9, 40) * (x * x - 1) + F(13, 6) * (x - 1) ** 2


def coslow(k, x):
    return sum((2 * k * x * x) ** j / fac(2 * j) for j in range(1, 13))


def check():
    c = F(81, 100)
    assert sum(F(2, (2 * i + 1) * 3 ** (2 * i + 1)) for i in range(10)) + F(
        3, 3**21
    ) < F(6932, 10000)
    # v<=.08; t=x/sqrt(v); for x<=1 use g(x)<=x^4/12+.11*x^6
    assert F(1, 12) * (expup(F(2)) - 1) < c * F(16, 24)
    assert F(11, 100) * F(8, 100) * (expup(F(2)) - 1) < c * F(64, 720)
    # x>1 ratio <= .1932+.225/4+(13/6)/16 < .386
    assert F(386, 1000) * (expup(F(2)) - 1) < c * sum(
        F(4**j, fac(2 * j)) * F(25, 2) ** (j - 2) for j in range(2, 7)
    )
    for left, r, k in [
        (8, 15, 20),
        (15, 18, 13),
        (18, 22, 8),
        (22, 27, F(13, 2)),
        (27, 35, F(21, 4)),
        (35, 45, 4),
    ]:
        k = F(k)
        B = max((expup(k * v) - 1) / v**2 for v in (F(left, 100), F(r, 100)))
        assert g(F(1, 4)) * 16 * B < c * k
        for i in range(125, 1500):
            x = F(i, 500)
            assert g(x + F(1, 500)) * B < c * coslow(k, x), (left, i)
        assert F(3) * 9 * B < c * coslow(k, F(3))
    print("scalar bounds passed")


if __name__ == "__main__":
    check()
