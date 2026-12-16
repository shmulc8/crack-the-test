"""Verify the finite spectral entropy certificates using rational arithmetic."""

from pathlib import Path
from fractions import Fraction as F
from functools import lru_cache
import csv
from finite_scalar import check

HERE = Path(__file__).resolve().parent
if not __debug__:
    raise RuntimeError("Enable assertions")


def logseries(y):
    assert 1 <= y <= 2
    z = (y - 1) / (y + 1)
    return sum(2 * z**j / j for j in range(1, 25, 2))


two = logseries(F(2))


@lru_cache(None)
def logup(y):
    j = y.numerator.bit_length() - y.denominator.bit_length()
    if y < F(2) ** j:
        j -= 1
    return j * two + logseries(y / F(2) ** j) + (1 + abs(j)) * F(1, 10**12)


def certificate(n, q, ai, mi):
    """Prove an exclusion. Return a positive lower bound on slack per row."""
    assert 1 <= q <= n and ai > 0
    a, m, r = F(ai, 100), F(mi, 1000), F(q, n)
    d = r / a
    b = F(3, 10)
    assert a > 0 and 0 < d <= F(45, 100)
    C = r * (F(1, 4) + d / 12)
    goal = (n - 1) * two / q - logup(F(355 * n, 113 * 8)) / 2 - F(2, 3) / (a * n)

    def slack(x):
        s = max(a, b * x)
        t = s + x
        v = max(F(0), d - (1 + d) * r / t)
        e = max(F(0), F(81, 100) * v * v - (1 - d) * d * v / 2)
        return goal + m * (x - 1) - logup(t) / 2 - C * (1 / s - 1 / t) - x / r * e

    # The two endpoints bound the convex part by its chord. The second
    # derivative controls the possible excess of the concave part.
    def interval(x, y, u, w, depth):
        assert min(u, w) > 0 and depth < 40, (n, q, x, y, float(min(u, w)))
        t = x + max(a, b * x)
        slope = 1 if y <= a / b else 1 + b
        cost = ((y - x) * slope / t) ** 2 * (F(1, 16) + C / (4 * t))
        if min(u, w) > cost:
            return min(u, w) - cost
        z = (x + y) / 2
        p = slack(z)
        return min(interval(x, z, u, p, depth + 1), interval(z, y, p, w, depth + 1))

    # Split where max(a,b*x) changes slope.
    pts = sorted({F(0), min(F(q), a / b), F(q)})
    return min(interval(x, y, slack(x), slack(y), 0) for x, y in zip(pts, pts[1:]))


def verify():
    check()
    rows = [
        tuple(map(int, line))
        for line in csv.reader((HERE / "witness.csv").read_text().splitlines())
    ]
    margins = [certificate(*case) for case in rows]
    print("cases", len(rows), "min slack", float(min(margins)))
    base = list(csv.DictReader((HERE / "reference.csv").read_text().splitlines()))
    assert [int(x["n"]) for x in base] == list(range(16, 1026))
    data = []
    for x in base[4:]:
        n, old, h = map(int, (x["n"], x["beta_lower"], x["beta_upper"]))
        lo = max([old] + [q + 1 for N, q, _, _ in rows if N <= n])
        assert lo <= h
        data.append([n, old, lo, h, lo - old])
    from collections import Counter

    print(Counter(x[-1] for x in data), next(x for x in data if x[-1]), data[-1])
    assert len(rows) == 191 and len(set(rows)) == 191
    assert all(20 <= n <= 1025 and 1 <= q <= n for n, q, _, _ in rows)
    assert Counter(x[-1] for x in data) == {0: 129, 1: 242, 2: 298, 3: 283, 4: 54}
    assert data[-1] == [1025, 211, 215, 256, 4]
    import io

    with io.StringIO() as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["n", "old", "new", "upper", "gain"])
        w.writerows(data)
        assert f.getvalue() == (HERE / "improved.csv").read_text()
    print("Comparison table reproduced exactly.")


if __name__ == "__main__":
    verify()
