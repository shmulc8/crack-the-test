# Metric Dimension of Hypercubes: Exact Values, Fourier Bounds, and Detecting Matrices

[Combined paper](paper/main.pdf) · [Source and checks](paper/) · [Reproducibility guide](REPRODUCIBILITY.md) · [Results](FINDINGS.md)

| Cube dimensions | Exact metric dimension | Matching certificate |
|---|---:|---|
| 14, 15 | 9 | [8 binary weighings on 14 coins](matrices/M14_le_8.txt) |
| 16, 17, 18 | 10 | [9 binary weighings on 17 coins](matrices/M17_le_9.txt) |

The paper develops three complementary ways to study the same question:
exact enumeration, analytic bounds on collisions, and explicit detecting
matrices. Its analytic results include \(\beta(Q_{29})\ge13\), at least
2,406,510 unresolved pairs for twelve landmarks in \(Q_{29}\), and improved
lower bounds at several larger dimensions. The [finite-bound table](experiments/finite-bounds/bounds.csv)
records the computed range and the [Fourier note](preprint/FOURIER.md)
explains the collision-probability method.

One [search](experiments/q16/) supplies both lower bounds. Its first stage
rules out an 8×14 detecting matrix. Comparing the closest two rows and
handling the remaining orthogonal frames then rules out a 9×16 matrix.
Adding one row and one column to each binary certificate gives the
matching sign matrices. This also proves **D(8) = 14** and
**M(15) = M(16) = M(17) = 9**.

Explore the [interactive comparison](experiments/q16/cube-collisions.html).
[Four edits across three questions](experiments/q18/four-changes.html) took
a strategy with 64 ties to a [10×18 detector](matrices/beta_Q18_le_10.txt).
The [search and verification](experiments/q18/) also give **T(5) = 11**
with 30 equivalence classes. The [Q₁₉ experiments](experiments/q19/) leave 10 ≤ β(Q₁₉) ≤ 11.
If ten landmarks suffice, the group of signed row permutations preserving
the columns up to sign must have order a power of two (Appendix D).

The [Lean checks](experiments/q16/lean/) cover both the Q₁₈ and M(17) certificates,
algebraic reductions and one complete exclusion branch. The full exclusion relies on enumeration in Rust.

The [Fourier explanation](preprint/FOURIER.md), [novelty audit](preprint/NOVELTY.md) and [literature audit](paper/LITERATURE.md) document methods, prior work and limits on priority claims.

## What did we check exhaustively?

There are two separate questions.

**Can ten sheets work for 18 true-or-false questions?** Pick the
[ten sheets](matrices/beta_Q18_le_10.txt) we found. For each of the
262,144 possible answer keys, write down the ten scores in order.
Every list is different. A single successful choice of sheets suffices.

**Could nine sheets work?** If so, fix the last two correct answers.
They now contribute a known number of points to each sheet. Subtract
those points to get nine sheets that work for 16 questions. So we
only need to exclude nine sheets on 16 questions.

The search covers every such set of sheets, grouping equivalent choices
together. For example, swapping the names of two questions everywhere
cannot create or resolve a tie. Flipping all answers on a sheet replaces
a score of s by 16−s, which carries the same information.

Choose the pair of sheets that agree most after allowing this flip.
They disagree in d positions, where d is between 0 and 8. To see why
the pair helps, suppose d = 3. On the 13 questions where they agree,
let the number of correct guesses be A. On the remaining three,
suppose the first gets B right. Then the scores are A+B and A+3−B.
Adding them gives 2A+3. That tells us A, and now we can recover B.
The two scores separate the questions into two blocks.

For d up to 6, the program lists all ways the other seven sheets can
look on the agreement block, up to symmetry, discarding any layout that
already ties there. It tests whether the other block can complete any
survivor. For d = 7 or 8 the rows must be almost balanced against one
another. The Walsh calculation gives just three possible starting
patterns of five rows, and the program checks their extensions.
[The case counts, proof and replay commands](experiments/q16/) explain
how coverage is checked. Every nine-sheet choice leaves at least 16
pairs tied on the 16-question quiz.

## 1. Exact values: β(Q₁₄) = β(Q₁₅) = 9

The first 13 terms of [OEIS A303735](https://oeis.org/A303735) are
`1,2,3,4,4,5,6,6,7,7,8,8,8`. Victor S. Miller computed the values for
n = 11–13 using MaxSAT. The next two terms, both 9, are also in the sequence.

| | result |
|---|---|
| **β(Q₁₄) = 9** | exhaustive: no 8×14 detecting matrix exists (and none for 7×14) |
| **β(Q₁₅) = 9** | corollary below, with its own certificate |
| **M(14) = 8** | literature-derived coin-weighing value, with an explicit certificate |

β(Q₁₅) ≥ 9 follows because deleting a column from an 8×15 detecting matrix would
leave an 8×14 one, so no 8×15 exists either. The matching upper bound is
[`matrices/beta_Q15_le_9.txt`](matrices/beta_Q15_le_9.txt), a 9×15 detecting
matrix found here and checkable in seconds — so both halves of β(Q₁₅) = 9 are
self-contained rather than resting on a published resolving set.

**M(14) = 8.** The Erdős–Rényi constant M(n) is the least number of {0,1}
weighings that separate every subset of n coins on a spring scale. It is a
different quantity from β(Q_n), which counts ±1 rows, and the two are only
pinned to within one of each other:

> β(Q_n) − 1 ≤ M(n) ≤ β(Q_n).

For the right inequality, normalize the first row of a detecting matrix to
all +1 by column sign flips. Weigh all coins once to learn the size of the
unknown subset, then use the 0/1 mask (1 − s)/2 for each other sign row s.
The count and the masked counts determine the original signed row sums. For
the left inequality, use the all-ones row and the sign rows 1 − 2r obtained
from each binary weighing row r; the signed sums then determine all the
weighing counts.

The value M(14) = 8 already follows from two sources: [Lu–Ye, Theorem 3.4
and Table 2](https://arxiv.org/html/2012.00396) give Ψ(Q₁₄) ≤ 9 (VNS and IPBS columns) and
Ψ(Qₙ) = M(n) + 1; [McKay's catalogue](https://users.cecs.anu.edu.au/~bdm/data/dissociated.html)
gives a maximum of 12 dissociated vectors in {0,1}⁷, ruling out seven
weighings for 14 coins. The computation here also gives M(14) ≥ β(Q₁₄) − 1 = 8,
and [the binary matrix](matrices/M14_le_8.txt) independently witnesses M(14) ≤ 8.

Code, method and reproduction instructions: [`enumerate/`](enumerate/). The
search also reproduces β(Q₁₁) = β(Q₁₂) = β(Q₁₃) = 8 in about a second each,
agreeing with Miller's independent MaxSAT computation. That is a useful external
control on the method at smaller parameters; it does not independently verify
the decisive 8×14 run.

The code-level exhaustiveness argument is written out in
[`enumerate/ENUMERATION_PROOF.md`](enumerate/ENUMERATION_PROOF.md), including
the proof obligations for every pruning rule and the ten-way split. A separate
small Python enumerator checks complete solution sets, symmetry representatives,
and partition unions on tractable instances directly.
In the earlier 8×14 audit, all ten complete node vectors matched across
the original C and Rust implementations. The maintained enumerator is Rust.

## 2. Explicit upper-bound certificates

<!-- CURRENT_RESULTS:BEGIN -->
As of **2026-12-13**. Exact β(Q_n) for n=1..18: `[1, 2, 3, 4, 4, 5, 6, 6, 7, 7, 8, 8, 8, 9, 9, 10, 10, 10]` (index n starts at 1).

The following are certificate-backed upper bounds; each gives a strategy using q fixed landmark queries and one deduced final submission (q+1 attempts). Their optimality is not established:

| n | bound from the cited literature | certified statement | certificate | guaranteed attempts |
|---:|---|---|---|---:|
| 22 | 13 (Cáceres et al. and Lu–Ye) | `beta(Q_22) <= 12` | [`experiments/paired-rows/seeds/beta_Q22_le_12.txt`](experiments/paired-rows/seeds/beta_Q22_le_12.txt) | 13 |
| 24 | 14 (Hertz 2020; Lu–Ye 2022) | `beta(Q_24) <= 13` | [`matrices/beta_Q24_le_13.txt`](matrices/beta_Q24_le_13.txt) | 14 |
| 26 | 14 (Cáceres et al. and Lu–Ye) | `beta(Q_26) <= 14` | [`matrices/beta_Q26_le_14.txt`](matrices/beta_Q26_le_14.txt) | 15 |
| 27 | 15 (Cáceres et al. and Lu–Ye) | `beta(Q_27) <= 14` | [`experiments/paired-rows/seeds/beta_Q27_le_14.txt`](experiments/paired-rows/seeds/beta_Q27_le_14.txt) | 15 |
| 29 | 15 (Cáceres et al. and Lu–Ye) | `beta(Q_29) <= 15` | [`matrices/beta_Q29_le_15.txt`](matrices/beta_Q29_le_15.txt) | 16 |

`M(14) = 8` is exact; its certificate is [`matrices/M14_le_8.txt`](matrices/M14_le_8.txt).

[`M(23) <= 12`](matrices/M23_le_12.txt) follows from a binary projection of the Q₂₄ matrix. The direct check covers all 8,388,608 subset sums.

The ternary lifts also certify [`M(21) <= 11`](experiments/paired-rows/seeds/M21_le_11.txt) and [`M(26) <= 13`](experiments/paired-rows/seeds/M26_le_13.txt).

The [sign-only paired-row construction](experiments/paired-rows/) improves the shifted Lu–Ye Table 4 comparison in **30 dimensions** from Q35 through Q93. The [coupled sign and ternary table](experiments/finite-bounds/bounds.csv) raises that count to **41** over the same range. See the [prior-art audit](preprint/NOVELTY.md).

The [9×16 exclusion](experiments/q16/README.md) and [10×18 certificate](matrices/beta_Q18_le_10.txt) give **E(9) = 15** and **D(8) = 14**. The weighing numbers [M(15)](matrices/M15_le_9.txt), [M(16)](matrices/M16_le_9.txt) and [M(17)](matrices/M17_le_9.txt) are all 9.
<!-- CURRENT_RESULTS:END -->

[Cáceres et al., Theorem 4.1](https://arxiv.org/pdf/math/0507527#page=4),
applied to Q₁ × Qₙ₋₁, gives β(Qₙ) ≤ Ψ(Qₙ₋₁).
[Lu–Ye, Table 3](https://arxiv.org/html/2012.00396) gives Ψ(Q₂₅) ≤ 14
and Ψ(Q₂₈) ≤ 15. The Q₂₆ and Q₂₉ matrices thus give explicit witnesses for
bounds that already follow from the literature. Lu–Ye also explicitly note β(Q₂₈) ≤ Ψ(Q₂₈) ≤ 15.

In riddle form, a score-only true/false test with 24, 26 or 29 questions
can be guaranteed perfect in at most 14, 15 or 16 attempts, respectively.
[Interactive demo](https://crack-the-test.netlify.app).

## 3. Finite bounds through Q₁₀₂₅

The [two-sided table](experiments/finite-bounds/bounds.csv) gives lower and
upper bounds for every dimension from 16 to 1025. For example,
11 ≤ β(Q₂₄) ≤ 13, 13 ≤ β(Q₂₉) ≤ 15 and 30 ≤ β(Q₉₃) ≤ 36.
The [proof, generator and checks](experiments/finite-bounds/README.md)
use a finite Fourier sum to exclude row counts and optimize the split in
the paired-row construction. For dimensions 16 through 19 the lower
bound comes from the [9×16 exclusion](experiments/q16/). The product
Fourier test first excludes nine rows at dimension 20.

## Why a sign matrix is a certificate

**Lemma.** Let W be a q×n matrix with entries ±1 such that no nonzero
z ∈ {−1,0,1}ⁿ satisfies Wz = 0. Then the q vertices vᵢ = (1 − rowᵢ)/2 ∈ {0,1}ⁿ
form a resolving set of Q_n, hence β(Q_n) ≤ q.

*Proof.* For x, y ∈ {0,1}ⁿ, the Hamming distances satisfy
d(x, vᵢ) − d(y, vᵢ) = Σⱼ (xⱼ − yⱼ)(1 − 2vᵢⱼ) = rowᵢ · (x − y).
If x ≠ y have equal distance to every vᵢ, then z = x − y is a nonzero vector in
{−1,0,1}ⁿ with Wz = 0 — contradiction. ∎

Call such a W a **detecting matrix**. The lemma runs both ways: an upper bound is
certified by exhibiting one, while a *lower* bound requires proving
that no such matrix exists at a smaller height. Hence β(Q_n) = min { q : a q×n detecting matrix
exists }, which is exactly what [`enumerate/`](enumerate/) decides.

## Verify it yourself

Current result metadata lives in [`results.json`](results.json). Run
`python3 sync_results.py --check` to check the summary above, or `--write`
after updating the metadata. The certificate checks below verify the mathematics.

The search and verification programs build together with Cargo. The verifier
accepts either sign matrices or binary weighings. It solves parity equations
for possible supports and signs, then checks integer equalities. The optional
`--count` mode cross-checks small instances by meet-in-the-middle enumeration.

```sh
cargo build --release --locked
target/release/verify matrices/beta_Q17_le_10.txt
target/release/verify matrices/M16_le_9.txt
target/release/verify --count matrices/beta_Q24_le_13.txt
./test.sh
```

The suite checks the certificates, positive and negative controls, and proof
records. Set `CHECK_RUST=1` to include the extra enumeration controls.
See [reproduction](REPRODUCIBILITY.md) for fresh exhaustive runs.

For the lower bound, `enumerate/ladder.sh` checks the negative and positive
ladder instances for n = 4…13 and then settles 8×14. The 9×15 certificate
and column deletion supply the remaining upper bounds for n = 14, 15.

## How the results were found

**The exact value (β(Q₁₄))** came from exhaustive enumeration, not search.
Normalising row 0 to all +1 makes every column one of 2^(q−1) types and turns
"detecting" into "all 2ⁿ subset sums are distinct"; a depth-first walk over
n-subsets with Read–Faradžev orderly generation then settles existence outright.
Details in [`enumerate/README.md`](enumerate/README.md).

**The original sign matrices for Q₂₄, Q₂₆ and Q₂₉** came from simulated annealing over ±1 sign matrices, scored
by exact ternary-kernel size (millions of candidates over ~10 CPU-days). The
15×29 fell to annealing directly. The other two came from a cheaper trick —
deleting columns preserves detection, while row/column slices must be checked
again: the 14×26 turned up inside a random
row/column slice of an already-solved 15×29, and the 13×24 came from
industrializing that observation, slicing many 13×23 children and scanning all
2¹³ candidate extension columns for each; two independent slices extended by the
same column. Deleting any column of a valid certificate keeps it valid, so the
15×29 also witnesses β(Q₂₇), β(Q₂₈) ≤ 15, the 14×26 gives β(Q₂₅) ≤ 14, and the
13×24 gives β(Q₂₃) ≤ 13. A separate [ternary construction](experiments/finite-bounds/)
now gives β(Q₂₇) ≤ 14 and β(Q₂₂) ≤ 12.

The larger matrices use a different method. Subtracting two rows in each
pair isolates a smaller detecting matrix and an identity block. Parity forces
the coefficients of the identity block to vanish. See the
[proof and reproduction commands](experiments/paired-rows/README.md).

## Search code

- [`experiments/entropy-reduction/`](experiments/entropy-reduction/) — experimental exact-entropy and row-reduction search with a separate certificate checker. It has checked nonexistence proofs through 6×9; its bounded 7×11 and 8×14 runs remain inconclusive.
- [`enumerate/`](enumerate/) — the exhaustive enumerator behind β(Q₁₄) = 9.
  It includes a safe Rust implementation and a direct Python reference
  check of small instances.
- [`search/`](search/) — the annealer and extension pipelines behind the upper
  bounds, plus a methods write-up in [`search/METHODS.md`](search/METHODS.md)
  that includes what did *not* work on the lower-bound side.

The saved matrices can be checked without rerunning their discovery searches.

## References

- OEIS [A303735](https://oeis.org/A303735) — metric dimension of Q_n; exact
  values through n = 15, with a(11)–a(13) contributed by V. S. Miller.
- R. C. Read, *Every one a winner, or how to avoid isomorphism search*, Ann.
  Discrete Math. 2 (1978); I. A. Faradžev (1978) — orderly generation, the
  isomorph-rejection technique used by the enumerator.
- N. Mladenović, J. Kratica, V. Kovačević-Vujčić, M. Čangalović, *Variable neighborhood
  search for metric dimension and minimal doubly resolving set problems*, EJOR 220 (2012).
- N. Nikolić, M. Čangalović, I. Grujičić, *Symmetry properties of resolving sets and
  metric bases in hypercubes*, Optim. Lett. 11 (2017) — greedy bounds to n=22, then
  dynamic-programming bounds for 23 ≤ n ≤ 90.
- J. Cáceres et al., [*On the Metric Dimension of Cartesian Products of Graphs*](https://doi.org/10.1137/050641867), SIAM J. Discrete Math. 21 (2007), 423–441.
- A. Hertz, *An IP-based swapping algorithm for the metric dimension and minimal doubly
  resolving set problems in hypercubes*, Optim. Lett. (2020).
- C. Lu, Q. Ye, *A bridge between the minimal doubly resolving set problem in (folded)
  hypercubes and the coin weighing problem*, Discrete Appl. Math. 309 (2022),
  [arXiv:2012.00396](https://arxiv.org/abs/2012.00396).
- S. Söderberg, H. S. Shapiro, *A combinatory detection problem*, Amer. Math. Monthly 70 (1963) 1066–1070 — foundational algebraic Kronecker product construction for detecting matrices and early bounds (including f(15) ≤ 9 and f(26) ≤ 15).
- R. K. Guy, R. J. Nowakowski, *Coin-Weighing Problems*, Amer. Math. Monthly 102 (1995) 164–167 — comprehensive survey of coin-weighing variants, exact-weight spring balance models, and historical bounds.
- P. Erdős, A. Rényi, *On two problems of information theory*, Publ. Math. Inst.
  Hungar. Acad. Sci. 8 (1963) — the coin-weighing problem and the constant M(n).
- D. G. Cantor, W. H. Mills, *Determination of a subset from certain combinatorial
  properties*, Canad. J. Math. 18 (1966) — the classical construction behind the
  n=30 riddle answer of 17 attempts.

## License

MIT
