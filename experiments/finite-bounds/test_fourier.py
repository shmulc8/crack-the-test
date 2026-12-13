"""Small independent checks of the Fourier identity and integer enclosures."""
from collections import Counter
from itertools import product
from math import cos, log2, pi, prod
import unittest
from fractions import Fraction as F
import ball
import orbit

from fourier import (UNIT, ONE, cos_interval, large_expectation, log_cos_sq,
                     log_lower, margin)


class FourierTests(unittest.TestCase):
    def test_grid(self):
        # All sign matrices with a + top row at q=2,n=3 and q=3,n=3.
        # p=4, one half-integral coordinate. No witness formula used here.
        for q in [2, 3]:
            for tail in product((-1, 1), repeat=3 * (q - 1)):
                cols = [(1,) + tail[i::3] for i in range(3)]
                sums = Counter(tuple(sum(x * y for x, y in zip(bits, row))
                                     for row in zip(*cols)) for bits in product((0, 1), repeat=3))
                expected = sum(c * c for c in sums.values()) / 64
                actual = 0
                for point in product(range(4), repeat=q):
                    t = (point[0] - 0.5,) + point[1:]
                    actual += prod(cos(pi * sum(x*y for x, y in zip(v, t)) / 4)**2 for v in cols)
                self.assertAlmostEqual(actual / 4**q, expected, places=12)

    def test_intervals(self):
        for p in [2, 4, 16, 32, 64, 128, 256, 512, 1024]:
            for k in range(p + 1):
                a, b = cos_interval(k, p)
                self.assertLessEqual(a, b)
                self.assertAlmostEqual(a / ONE, cos(pi*k/p), places=14)
                self.assertAlmostEqual(b / ONE, cos(pi*k/p), places=14)
        for i in range(1, 201):
            value = log_lower(i, 97) / UNIT
            self.assertLessEqual(value, log2(i/97) + 1e-14)
            self.assertLess(log2(i/97) - value, 2 / UNIT)

    def test_binomial_tail(self):
        for total, p in [(73, 32), (925, 128), (4097, 256), (5431, 512)]:
            c, num = 1, 0
            for j in range(total + 1):
                num += c * log_cos_sq(2*j - total, p)
                c = c * (total-j) // (j+1)
            exact = num // (1 << total)
            self.assertIn(large_expectation(total, p), [exact-1, exact])

    def test_signs(self):
        for xs in [(1, 1, 4), (0, 3, 3, 5), (2, 4, 6, 8, 10)]:
            sums = Counter(sum(x*y for x, y in zip(xs, signs))
                           for signs in product((-1, 1), repeat=len(xs)))
            self.assertEqual(dict(orbit.signed_sums(xs)), sums)
        for i in range(-83, 1):
            z = i * UNIT + 12345
            self.assertLessEqual(orbit.exp_lower(z) / orbit.SCALE, 2**(z/UNIT) * (1+1e-15))
        self.assertEqual(orbit.log_error(), 1)
        for z in (-1671937800, -147003135, -37, 0, 1):
            self.assertGreaterEqual(orbit.exp_upper(z)/orbit.SCALE,
                                    2**(z/UNIT) * (1-1e-15))
        self.assertEqual(orbit.gain(0, 1, 0, 0), 0)
        self.assertEqual(orbit.gain(UNIT, 1, 1, 1), UNIT//4)
        self.assertEqual(orbit.gain(-3*UNIT, 1, 1, 1), 2*UNIT)

    def test_sphere(self):
        # A coordinate of the ordinary unit two-sphere is uniform on [-1,1].
        from math import sin
        for k in (1, 10, 29):
            self.assertAlmostEqual(float(ball.characteristic(4, 3, F(1, 2), k)),
                                   sin(2*k)/(2*k), places=14)
        for bad in [(3, 10, 35, 900000), (3, 10, 40, 1010000)]:
            with self.assertRaises(ValueError):
                ball.margin(*bad)
        self.assertLess(ball.margin(59, 223, 376, 852503), 0)
        self.assertGreater(ball.margin(59, 224, 376, 852503), 0)

    def test_conditions(self):
        for args in [(9, 32, 32, 8, 1), (9, 20, 30, 8, 1),
                     (9, 20, 32, 8, 0), (9, 20, 32, 16, 1)]:
            with self.assertRaises(ValueError):
                margin(*args)
        self.assertLess(margin(9, 15, 32, 8, 1), 0)
        self.assertGreater(margin(9, 20, 32, 8, 1), 0)


if __name__ == "__main__":
    unittest.main()
