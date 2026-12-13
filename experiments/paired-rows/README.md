# More columns from paired rows

A 9×15 sign matrix gives an 18×38 matrix, which in turn gives a 36×93
matrix. The last certificate guarantees a perfect score on 93 questions in
**37 attempts**, including the final submission. The same construction gives
35 binary weighings for 92 coins.

This directory records the sign-only construction. The [coupled construction](../finite-bounds/)
extends the shifted comparison below to 41 dimensions through Q₉₃.
The sign-only recursion is a case of [Mow](https://doi.org/10.1109/TIT.2008.2008139),
Theorems 9 and 8. Its width also appears in Theorems 3 and 10.
See the [comparison by seed set](../../preprint/NOVELTY.md). Run
`python3 experiments/paired-rows/ternary.py` from the repository root to
reproduce the additional standalone 12×22 and 14×27 matrices and their
binary projections in [seeds](seeds/). The two matrices use the 6×14
ternary block as the half-difference of the last six rows and their partners.
The chosen pivot belongs to the left block, so its integer coefficient
cancels in the differences just as in the proof below.

## What improves

The comparison uses [Lu and Ye, Tables 3–4](https://arxiv.org/pdf/2012.00396#page=13)
and the shift β(Qₙ) ≤ Ψ(Qₙ₋₁) from
[Cáceres et al., Theorem 4.1](https://arxiv.org/pdf/math/0507527#page=4).
The shift matters. For example, Table 4 gives Ψ(Q₉₂) ≤ 38, hence β(Q₉₃) ≤ 38.
The matrix below gives β(Q₉₃) ≤ 36. These are **upper bounds**. The comparison
establishes neither optimality nor priority over all other constructions.

The first column lists **all 30 dimensions** where the displayed construction
beats that comparison. Each sign file covers the largest dimension in its row.
Delete arbitrary columns for smaller dimensions. The last column gives the
corresponding binary certificate at the endpoint.

| Dimensions n | Shifted table bound on β | Certified β at most | Row split | Weighings at most |
|---|---|---|---|---|
| 35 | 18 | [17](certificates/beta_Q35_le_17.txt) | 9 + 8 | [M(34) ≤ 16](certificates/M34_le_16.txt) |
| 37–38 | 19 | [18](certificates/beta_Q38_le_18.txt) | 9 + 9 | [M(37) ≤ 17](certificates/M37_le_17.txt) |
| 39–41 | 20 | [19](certificates/beta_Q41_le_19.txt) | 10 + 9 | [M(40) ≤ 18](certificates/M40_le_18.txt) |
| 42–45 | 21, 21, 22, 22 | [20](certificates/beta_Q45_le_20.txt) | 10 + 10 | [M(44) ≤ 19](certificates/M44_le_19.txt) |
| 46 | 22 | [21](certificates/beta_Q46_le_21.txt) | 11 + 10 | [M(45) ≤ 20](certificates/M45_le_20.txt) |
| 47–48 | 23 | [22](certificates/beta_Q48_le_22.txt) | 11 + 11 | [M(47) ≤ 21](certificates/M47_le_21.txt) |
| 50–51 | 24, 24 | [23](certificates/beta_Q51_le_23.txt) | 13 + 10 | [M(50) ≤ 22](certificates/M50_le_22.txt) |
| 56 | 26 | [25](certificates/beta_Q56_le_25.txt) | 13 + 12 | [M(55) ≤ 24](certificates/M55_le_24.txt) |
| 59–60 | 27 | [26](certificates/beta_Q60_le_26.txt) | 13 + 13 | [M(59) ≤ 25](certificates/M59_le_25.txt) |
| 62 | 28 | [27](certificates/beta_Q62_le_27.txt) | 14 + 13 | [M(61) ≤ 26](certificates/M61_le_26.txt) |
| 69 | 30 | [29](certificates/beta_Q69_le_29.txt) | 16 + 13 | [M(68) ≤ 28](certificates/M68_le_28.txt) |
| 83 | 34 | [33](certificates/beta_Q83_le_33.txt) | 17 + 16 | [M(82) ≤ 32](certificates/M82_le_32.txt) |
| 85–86 | 35 | [34](certificates/beta_Q86_le_34.txt) | 17 + 17 | [M(85) ≤ 33](certificates/M85_le_33.txt) |
| 87–89 | 36 | [35](certificates/beta_Q89_le_35.txt) | 18 + 17 | [M(88) ≤ 34](certificates/M88_le_34.txt) |
| 90–93 | 37, 37, 38, 38 respectively | [36](certificates/beta_Q93_le_36.txt) | 18 + 18 | [M(92) ≤ 35](certificates/M92_le_35.txt) |

**A smaller result from an existing matrix.** The [13×24 certificate](../../matrices/beta_Q24_le_13.txt)
also yields [M(23) ≤ 12](../../matrices/M23_le_12.txt). Normalize its first row
and fourth column to +, delete both, and replace each remaining minus by 1
and plus by 0. All 8,388,608 subset sums are distinct, checked directly with
`target/release/verify`. Lu and Ye's Table 3 and Theorem 3.4 give M(23) ≤ 13.
The binary certificate also gives Ψ(Q₂₃) ≤ 13. The original β(Q₂₄) ≤ 13
by itself would not justify this inference.

## Proof for sign matrices

Let E(q) be the maximum number of columns of a detecting sign matrix with
q rows. Take detecting matrices A and B with a and b rows, a ≥ b ≥ 1.
Keep A on the left of the first a rows. On the right, put B in the first b
rows and pad the remaining rows with pluses. Append b−1 all-plus columns.
For each i from 1 to b, append a copy of top row i with the B part negated
and the i-th extra entry flipped, if i < b.

Suppose a ternary vector (x, y, z), partitioned into the A, B, and extra
columns, annihilates this matrix. Subtract each appended row from its top
partner and divide by two. The b resulting equations are

    By + (z, 0) = 0.

All coordinates of By are congruent modulo two since every sign is odd.
The last coordinate is zero, so all entries of z are even. They are ternary,
hence z = 0. Detection by B gives y = 0 and detection by A gives x = 0.
Consequently

    E(a+b) ≥ E(a) + E(b) + b − 1.

For example, take two copies of the repo's 9×15 matrix and add eight extra
columns. This gives 15 + 15 + 8 = 38. Doubling again gives 38 + 38 + 17 = 93.
For every integer t ≥ 0, iteration gives

    E(9 · 2^t) ≥ 1 + 2^t (14 + 9t/2).

For comparison, write G(q) for the sum of the binary digit counts of
0 through q−1. The classical G(q)+1 sign construction is tabulated in
[the CDMA literature, Table 2](https://arxiv.org/pdf/1806.03958#page=4).
Since G(9) = 13 and G(2q) = 2G(q) + q, the family above gains 2^t columns
over that formula at q = 9 · 2^t.

## Why the binary certificates also work

Choose a pivot column j. Flip columns to make the first row all plus,
then flip rows to make column j all plus. Drop the first row and column j
and map each remaining sign s to (1−s)/2.

Detection by the projected binary matrix is equivalent to the following
stronger property of the sign matrix. A kernel vector with ternary entries
away from j and an **unrestricted integer** at j must vanish. Indeed, the
first row fixes the coefficient at j to minus the sum of the others.
Subtracting the lower rows from the first and dividing by two gives exactly
the projected binary equations. Sign flips preserve the stated property.

At a leaf we check the projection separately. At a split inherit j from A.
Its coefficient cancels in every row difference, so the parity proof still
forces z and y to vanish. The stronger property of A then kills x.
This proves the binary claim at every level. The 1×1 leaf needs no test
because its sole column is nonzero.

The 9-, 13-, 14-, and 15-row leaves come from the existing sign certificates.
The [10-row](../../matrices/beta_Q18_le_10.txt) and [11-row](seeds/beta_Q19_le_11.txt)
leaves are explicit detecting sign matrices of widths eighteen and nineteen.
The width-eighteen matrix also gives M(17) ≤ 9 by deleting a normalized pivot
row and column and converting signs to binary. The saved seeds suffice to
reproduce the construction without stochastic search.

## Reproduce from the repository root

```sh
d=experiments/paired-rows
cargo build --release --locked --bin verify
python3 "$d/construct.py"
python3 "$d/check.py" target/release/verify
target/release/verify matrices/M23_le_12.txt
```

The generator compares the saved files by default. Use `--write` to regenerate
them. The independent checker reads the matrices, checks their half-differences,
recursively extracts both children, verifies every binary projection, and
checks the leaves with the compiled verifier. It also tests the verifier
against direct subset sums on small matrices and rejects malformed inputs.
The final Python command is optional and uses several GB of RAM.

### Independent direct verification

```sh
target/release/verify experiments/paired-rows/certificates/beta_Q38_le_18.txt
target/release/verify experiments/paired-rows/certificates/M37_le_17.txt
```

For sign input, normalize columns so the top row is all plus and replace
each lower row by half its difference from the top row. Keep the top row.
This preserves the integer kernel up to column sign flips. For either input
type the resulting matrix H is binary.

Write a nonzero ternary vector as s−2y where s is the binary support and
y marks negative entries. First enumerate nonzero s in the nullspace of H
modulo two. For each s, solve Hy = Hs/2 modulo two on that support. Fix
the first occupied sign positive to remove negation symmetry. Enumerate the
entire affine solution space and check Hy = Hs/2 over the integers. These
filters cannot omit a collision. No random hashes or floating-point tests
enter the verdict.

The direct verifier accepts up to 63 rows and 63 columns. Runtime is
exponential. Both the sign and binary files through the 23×50 endpoint were
also checked directly. Larger endpoints use the recursive proof above.
