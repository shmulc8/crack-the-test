# Finite lower and upper bounds for binary hypercubes

For the strongest bounds in this repository from 20 through 1025, see
the [combined table](../column-entropy/improved.csv), which adds the
[sequential entropy estimates](../column-entropy/).

[The Fourier baseline](bounds.csv) covers every n from 16 through 1025. Each row gives
a lower and upper bound on the **number of fixed landmarks** β(Qₙ).
A score-only test needs one more attempt for the deduced answer.
We make no claim of worldwide priority or optimality.

| n | Lower | Upper | G(q)+1 construction | Balanced splits |
|---:|---:|---:|---:|---:|
| 16 | 10 | 10 | 10 | 10 |
| 17 | 10 | 10 | 11 | 10 |
| 18 | 10 | 10 | 11 | 10 |
| 19 | 10 | 11 | 12 | 11 |
| 20 | 10 | 12 | 12 | 12 |
| 22 | 10 | 12 | 13 | 12 |
| 24 | 11 | 13 | 14 | 13 |
| 26 | 12 | 14 | 14 | 14 |
| 27 | 12 | 14 | 15 | 14 |
| 29 | 13 | 15 | 15 | 15 |
| 93 | 30 | 36 | 38 | 36 |
| 100 | 31 | 38 | 40 | 38 |
| 136 | 40 | 48 | 51 | 49 |
| 224 | 60 | 73 | 76 | 73 |
| 513 | 118 | 144 | 150 | 144 |
| 688 | 151 | 184 | 190 | 185 |
| 748 | 162 | 197 | 204 | 198 |
| 881 | 186 | 229 | 232 | 230 |
| 1025 | 211 | 256 | 256 | 256 |

## Reproduce

From the repository root, run the following with Python 3 and Rust.

```sh
d=experiments/finite-bounds
cargo build --release --locked --bin verify
python3 "$d/verify.py"
python3 "$d/test_fourier.py"
python3 "$d/compare_mow.py"
python3 "$d/bounds.py" --verifier target/release/verify
python3 "$d/near.py"
python3 "$d/bounds.py" --matrix 154 > /tmp/Q154.txt
python3 "$d/bounds.py" --weigh 153 > /tmp/M153.txt
```

The table check verifies the lower-bound witnesses, reconstructs all 256
row counts, checks the actual half-differences recursively down to exact
leaf checks, and compares the derived table with the saved file. Use
`--write` with `--verifier` to regenerate it. The optional export modes print
a sign matrix for n questions or a binary weighing matrix for n coins.
The direct Rust verifier is limited to 63 columns. Use the recursive check
above for the larger constructions.

## A finite Fourier obstruction

Let W have q rows and n sign columns wⱼ. Write X and Y for independent
uniform binary vectors of length n. W is detecting exactly when the collision
probability Pr[WX = WY] is 2⁻ⁿ. We lower-bound that probability **uniformly
over W**. A strict improvement over 2⁻ⁿ rules out all such matrices.

**1. Grid identity.** Choose a power of two p > n and integers mᵢ in
[0,p/2). Average the following nonnegative function over the pᵠ points
tᵢ ∈ {0,…,p−1} − mᵢ/2, with coordinates taken modulo p.

    F(t) = ∏ⱼ cos²(π ⟨wⱼ,t⟩ / p).

This is the characteristic function of W(X−Y) at 2πt/p. Each coordinate
of W(X−Y) has absolute value at most n. Averaging a nonzero frequency
over a shifted grid gives zero by the geometric series, since p > n.
Thus the uniform grid mean equals Pr[WX = WY].

**2. A distribution on the grid.** Draw independent Uᵢ ∼ Bin(mᵢ, 1/2).
Set tᵢ = Uᵢ − mᵢ/2 + (p/2)bᵢ modulo p, with b an independent uniform
even-weight binary q-vector. The shifted boxes are disjoint because mᵢ < p/2.
Writing Hₖ for the entropy in bits of Bin(k, 1/2), the entropy of this
distribution P is q−1 + Σᵢ Hₘᵢ. Each ⟨wⱼ,b⟩ is even, so the shift preserves F.
Every signed sum of the centered independent binomials has the same law as
B − T/2, with T = Σᵢ mᵢ and B ∼ Bin(T, 1/2). Take T odd so no cosine vanishes
on the support. Independence **between columns** is unnecessary.

**3. Weighted arithmetic–geometric mean.** The sum of F over the entire
grid dominates the sum over the support of P. The latter equals the
P-expectation of F/P. Concavity of log₂ therefore gives

    log₂ Pr[WX = WY] ≥ −q log₂ p + q−1 + Σᵢ Hₘᵢ
                       + n E log₂ cos²(π (B−T/2)/p).

Add n to the right side. A **positive** result proves β(Qₙ) ≥ q+1.
[Each witness](witnesses.csv) uses q−r copies of m and r copies of m+1.
For example (q,n,p,m,r) = (9,20,32,8,1) has T = 73 and margin above
0.28 bits. This rules out 9×20. Column deletion extends each exclusion to
larger n. The [9×16 exclusion](../q16/) supplies the floor of 10.

**Numerical rigor.** The verifier uses only integers. For cos(πk/p) it
reflects into the first quadrant and applies the half-angle formula with
outward-rounded square roots at scale 2⁹⁶. It bounds log₂ of a rational
from below by normalizing into [1,2), squaring 24 times, rounding down,
and extracting a bit whenever the result reaches 2. Each truncation can
only decrease the represented log. The final reported gap is rounded down
in units of 2⁻²⁴ bits.

For T ≤ 4096 the expectation uses all binomial coefficients. For larger
T = 2h+1 the symmetric terms at h−i and h+1+i are combined. Relative to
the central term, the next weight ratio is (h−i)/(h+i+2). Integer floors
and ceilings enclose these weights. All log costs are negative, so upper
weights in the numerator and lower weights in the denominator give a
lower bound on the quotient. The omitted tail is charged its full length
times the last upper weight and the worst possible log cost, at odd
residue p−1. The checks in [test_fourier.py](test_fourier.py) include raw
grid sums, invalid parameters, and comparisons with full binomial sums.

**Comparison.** All output coordinates of WX have the same parity. Each
has entropy Hₙ, since flipping a sign changes a Bernoulli summand by a
complement and a translation. Conditioning on the common fair parity bit
gives the necessary inequality n ≤ 1 + q(Hₙ − 1). In **1,003 of 1,010**
dimensions the table proves a stronger integer lower bound than this test
combined with the floor of 9. To certify a strict improvement at lower
bound L > 9 the checker verifies that q = L−1 still passes the entropy
inequality even with Hₙ rounded down.

## Beyond product measures

The [combined paper](../../paper/main.pdf) develops several refinements.
The first uses a probability law on the signs of the frequencies that
depends on the unknown row inner products. The best matrix-independent
Jensen law on the same grid is strictly too weak. At 12×29, the
[integer calculation](orbit.py) certifies the fixed-law optimum below
the collision threshold and the adaptive lower bound above it.
This gives β(Q₂₉) ≥ 13 and M(28) ≥ 12. Corollary 8 shows every twelve
landmarks leave at least 979,184 unordered pairs of vertices unresolved.

The second projects a uniform point on a higher-dimensional sphere.
[Five rational certificates](ball.py) raise the product bounds by one
at n = 224, 481, 688, 748 and 881. A [deformation of the sphere](ELLIPSOID.md)
adds lower bounds of 22, 63, 91 and 141 at widths 61, 238, 374 and
634. At width 29 this strengthens the guaranteed number of unresolved
pairs to **2,406,510**.

A [spherical harmonic of degree four](HARMONIC.md) gives lower bounds
of 90, 92, 129, 160, 170 and 191 at widths 369, 379, 570, 737, 792 and 909. Width 792 can
have all row inner products zero. Together the 219 certificates improve
on parity entropy in 999 of the 1,006 dimensions from 20 through 1025.

## Upper bounds from coupled sign and ternary constructions

Use S(q) and T(q) for the widths constructed with q sign and ternary rows.
The seeds are the one-entry sign matrix, the repository's 9×15 sign matrix,
the new 10×18 sign matrix from the Q₁₈ result, and two ternary blocks
[5×11](ternary_5x11.txt) and [6×14](ternary_6x14.txt). Other available sign
seeds are redundant at the widths attained here. The three rules below specialize [Mow](https://doi.org/10.1109/TIT.2008.2008139),
p. 96, Theorems 9, 8 and 5 in that order. See the
[full-text comparison](../../preprint/NOVELTY.md). For a ≥ b ≥ 1, maximize over the following options.

    T(b) ≥ S(b) + b − 1
    S(a+b) ≥ S(a) + T(b)
    T(a+b) ≥ T(a) + T(b) + b

See the [combined paper](../../paper/main.pdf) for proofs, small exhaustive checks
and two infinite families. The ternary seeds have 2,048 and 16,384 distinct
subset sums respectively. A sign matrix with five or six rows has width at
most six or eight, so the first rule alone misses at least one column at
each of these seeds. The six-row family gives 22, 56, 136, 320 and 736
columns on 12, 24, 48, 96 and 192 rows. The optimized table may do better.

[The checker](coupled.py) verifies the actual differences of row pairs and
their recursively certified children for all 256 row counts. The stronger
pivot property in the [binary projection proof](../paired-rows/README.md)
is inherited from the left sign child, since its pivot cancels from the
row differences. The right ternary block requires only ordinary detection.
Delete columns to reach intermediate widths.

The resulting upper bound improves the comparison using
[Cáceres et al., Theorem 4.1](https://arxiv.org/pdf/math/0507527#page=4)
and [Lu and Ye, Table 4](https://arxiv.org/pdf/2012.00396#page=13) in
**41 distinct dimensions through Q₉₃**. These are 35, 37–52, 54–63, 66–67,
69, 73, 83 and 85–93. Including the final shifted row at Q₉₄ gives
42 gains. The updated set of sign seeds gives 30 gains through Q₉₃, while the two
ternary seeds add 11 more. The [comparison script](compare_mow.py) records
the previous 40-dimension result and the new 41-dimension result, including
the additional crossing at Q₄₁.
Against Tables 2 and 3 with the same shift, the
12×22 and 14×27 certificates give 12 instead of 13, and 14 instead of 15.

The table includes three explicit baselines. Counts overlap and compare
only these constructions.

- **sign_split_upper** optimizes S(a)+S(b)+b−1 over all splits using
  the original sign seeds. The coupled construction improves 707 dimensions
  from 16 to 1025. With the 10×18 sign seed included in the sign baseline,
  the count falls to 567. The seed improves the previous coupled bounds
  in 31 dimensions.
- **classical_upper** uses G(q)+1, where G(q) is the total number of set
  bits in 0,…,q−1. See [Kulhandjian et al., Table 2](https://arxiv.org/pdf/1806.03958#page=4).
  Coupling improves 835 dimensions from 94 to 1025.
- **balanced_upper** starts with the entire coupled sign table through
  36 rows, including the Q₁₈ seed. It then permits equal or nearly equal sign splits, G(q)+1, or
  adding a row and column to isolate a new bit. Coupling improves 340
  dimensions from 94 to 1025.

## Near misses on the 16-cube

The experimental matrices below are **negative controls**, never upper-bound certificates.
A search varied one row at a time, enumerating the surviving ternary
relations of the other eight rows and scoring candidate replacements.
Two objectives give different answers. A nonzero relation with support s
and its negative account for 2^(16−s) unordered pairs of keys with equal
scores, by freely setting the common coordinates outside the support.

| 9×16 matrix | Nonzero kernel vectors | Unordered colliding key pairs | Keys with unique scores |
|---|---:|---:|---:|
| [Jung, §5 and archive](https://zenodo.org/records/24978843) | 6 | 9,216 | 50,176 |
| [Minimize kernel count](near_Q16_9.txt) | 2 | 4,096 | 57,344 |
| [Earlier pair search](near_Q16_pairs.txt) | 20 | 448 | 64,640 |
| [Best pair count found here](../q16/certificates/near368.txt) | 16 | 368 | 64,812 |

The first new matrix has just one relation up to sign, columns 2 + 3 = 11 + 16.
Two is the smallest possible nonzero count by negation symmetry. The second
leaves 448 doubletons and no larger classes. The last leaves 356 doubletons
and four tripletons among all 65,536 keys.
The [separate exhaustive computation](../q16/) proves β(Q₁₆) = 10.
It also proves that 544 is the minimum pair count when the minimum
row distance up to sign is at least seven.

[near.py](near.py) also fills the replay gap in Jung's Appendix A.2.
Trying every absent normalized column in the repo's original 9×15 gives a
minimum of eight nonzero vectors. Dropping the last column of the first new
matrix gives another detecting 9×15 whose 241 extensions have minimum two.
For the archive comparison, pass `--jung-archive /path/to/informatica-metric-dim-q16-1.0.2.zip`
to `near.py`. It reads the witness JSON without running archived code.

## Related work

- [Henry Chan Jung, December 2026](https://zenodo.org/records/24978843)
  gives a 10×16 extension of Cohen's 9×15 and DRAT exclusions for Q₃…Q₉.
  Proposition 1 provides the single-bit padding comparison above.
- [Zijie Gu, October 2026, Theorem 1.2 and Lemma 2.1](https://arxiv.org/pdf/2610.26970)
  use Gaussian kernels on vector subset sums. The asymptotic theorem fixes
  the dimension. The finite grid argument here handles growing q without
  an asymptotic error term.
- [Stefan Steinerberger, Theorem 1](https://arxiv.org/pdf/2208.12182#page=2)
  develops the squared-cosine integral for scalar distinct subset sums.
  It is a Fourier precedent for the collision identity.
- [Victor Miller, Rutgers seminar slides, September 2026](https://sites.math.rutgers.edu/~zeilberg/expmath/VictorMillerFall2026.pdf#page=15)
  use fixed-size subsets and hypergeometric entropy. The repo's
  [entropy experiment](../entropy-reduction/) already explores that approach.
- [Balogh et al., Improving Uniquely Decodable Codes in Binary Adder Channels](https://arxiv.org/pdf/2312.11723)
  increase the sum rate of multiuser codes. Their constituent codebooks
  may have more than two words. A rate gain there alone does not give
  additional independent binary columns in a detecting matrix.

## Replay the seed search

From this directory the following optional commands replay the two successful
annealing runs. The program uses an additive 64-bit fingerprint and a
meet-in-the-middle lookup for the search objective. A fingerprint collision
can overcount relations. The proof uses independent integer subset sums.
Floating-point library differences can change a stochastic search trajectory.

    cargo build --release --locked --bin ternary-search
    ../../target/release/ternary-search 5 > /tmp/five.txt && cmp /tmp/five.txt ternary_5x11.txt
    ../../target/release/ternary-search 6 > /tmp/six.txt && cmp /tmp/six.txt ternary_6x14.txt
    python3 lift.py
