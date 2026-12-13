#!/usr/bin/env python3
"""Exact lower bounds for hypercube metric dimension. Only integer arithmetic."""
import csv
from functools import lru_cache
from math import isqrt
from pathlib import Path

ONE = 1 << 96
BITS = 24
UNIT = 1 << BITS


def log_lower(num, den):
    """Return an integer <= UNIT * log2(num / den), by rounded-down squaring."""
    if num <= 0 or den <= 0:
        raise ValueError("log requires a positive ratio")
    power = num.bit_length() - den.bit_length()
    if power < 0:
        num <<= -power
    else:
        den <<= power
    if num < den:
        power -= 1
        num *= 2
    x = ONE * num // den
    for _ in range(BITS):
        x = x * x // ONE
        power *= 2
        if x >= 2 * ONE:
            x //= 2
            power += 1
    return power


@lru_cache(None)
def cos_interval(k, p):
    """Enclose ONE*cos(pi*k/p), where p is a power of two and 0 <= k <= p."""
    if k == 0:
        return ONE, ONE
    if k == p:
        return -ONE, -ONE
    if 2 * k > p:
        low, high = cos_interval(p - k, p)
        return -high, -low
    low, high = cos_interval(k, p // 2)
    return (isqrt((ONE + low) * ONE // 2),
            min(ONE, 1 + isqrt((ONE + high) * ONE // 2)))


@lru_cache(None)
def log_cos_sq(k, p):
    # cos^2(pi*k/(2p)) = (1 + cos(pi*k/p))/2.
    residue = k % (2 * p)
    low, _ = cos_interval(min(residue, 2 * p - residue), p)
    return log_lower(ONE + low, 2 * ONE)


def counts(m):
    c = 1
    for j in range(m + 1):
        yield j, c
        c = c * (m - j) // (j + 1)


@lru_cache(None)
def entropy_lower(m):
    return sum(c * log_lower(1 << m, c) for _, c in counts(m)) // (1 << m)


def large_expectation(total, p):
    """Lower bound the log expectation using relative weights from the center."""
    middle = total // 2
    lo = hi = ONE
    den = num = 0
    for i in range(middle + 1):
        # Symmetric terms j = middle-i and j = middle+1+i have equal cost.
        den += lo
        num += hi * log_cos_sq(2 * i + 1, p)
        if hi <= 2:
            # The remaining relative weights can only decrease. The most
            # negative log occurs at the odd residue closest to p.
            num += (middle - i) * hi * log_cos_sq(p - 1, p)
            break
        a, b = middle - i, middle + i + 2
        lo = lo * a // b
        hi = (hi * a + b - 1) // b
    return num // den


def expectation_lower(total, p):
    if total > 4096:
        return large_expectation(total, p)
    return sum(c * log_cos_sq(2 * j - total, p) for j, c in counts(total)) // (1 << total)


def margin(q, n, p, m, r):
    """A positive return value rules out a q x n sign matrix."""
    if not (q >= 1 and p > n >= 1 and p & (p - 1) == 0 and 0 <= r <= q
            and m >= 0 and 2 * (m + int(r > 0)) < p):
        raise ValueError("invalid grid or support")
    total = m * q + r
    if total % 2 == 0:
        raise ValueError("odd total needed to avoid zero cosines")
    entropy = (q - r) * entropy_lower(m) + r * entropy_lower(m + 1)
    expectation = expectation_lower(total, p)
    return ((n + q - 1 - q * (p.bit_length() - 1)) * UNIT
            + entropy + n * expectation)


def verify():
    with Path(__file__).with_name("witnesses.csv").open() as stream:
        for expected, row in enumerate(csv.DictReader(stream), 9):
            q, n, p, m, r = (int(row[key]) for key in ("q", "n", "p", "m", "r"))
            gap = margin(q, n, p, m, r)
            if q != expected or gap <= 0:
                raise ValueError(f"missing or inconclusive witness at q={expected}")
            yield q, n, gap


if __name__ == "__main__":
    for rows, dimension, lower in verify():
        print(f"beta(Q_{dimension}) >= {rows+1}  (gap >= {lower}/{UNIT} bits)")
