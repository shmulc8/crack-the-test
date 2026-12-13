"""Check the width-17 certificate via integer minors, independently of search."""
from collections import Counter
from itertools import product


def determinant(matrix):
    """Fraction-free elimination with row swaps."""
    rows = [list(r) for r in matrix]
    n = len(rows)
    denominator = sign = 1
    for j in range(n-1):
        if rows[j][j] == 0:
            pivot = next((i for i in range(j+1, n) if rows[i][j]), None)
            if pivot is None:
                return 0
            rows[j], rows[pivot] = rows[pivot], rows[j]
            sign = -sign
        for i in range(j+1, n):
            for k in range(j+1, n):
                value = rows[i][k]*rows[j][j] - rows[i][j]*rows[j][k]
                rows[i][k], rem = divmod(value, denominator)
                if rem:
                    raise ArithmeticError('inexact division')
        denominator = rows[j][j]
    return sign*rows[-1][-1]


def histogram(binary):
    def minor(columns):
        return determinant([[int(r[i]) for i in columns] for r in binary])

    pivots = (0, 2, 4, 6, 8, 10, 11, 13, 14)
    free = [i for i in range(17) if i not in pivots]
    if minor(pivots) != -100:
        raise ValueError('incorrect pivot determinant')
    # Entry i,j of adj(P) F is a single replacement determinant.
    rows = [[minor(pivots[:i]+(j,)+pivots[i+1:]) for j in free] for i in range(9)]
    if rows[1] != [41, 30, 7, -18, 14, 10, 6, -47]:
        raise ValueError('wrong congruence')
    counts = Counter()
    for v in product((-1, 0, 1), repeat=8):
        values = [sum(a*b for a, b in zip(r, v)) for r in rows]
        if values[1] % 100 == 0:
            counts[max(map(abs, values))] += 1
    return counts
