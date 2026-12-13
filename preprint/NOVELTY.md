# What survives the comparison with Mow?

**Assessment as of 13 December 2026.** Lead with the collision bound and the
strict separation of two Jensen optimizations at 12×29, together with the degree-four harmonic test. The construction
section is useful as an application of known theory to explicit seeds.
Avoid calling the recursion, the use of ternary entries, the Fourier identity
or the benchmark counts new.

## Corrections and scope

The earlier submission contained an invalid Lindström reference to
Studia Scientiarum Mathematicarum Hungarica 4 (1969), 119–124. Do not
use it. The revised arguments derive the needed implications and cite
[Mow](https://doi.org/10.1109/TIT.2008.2008139) for the augmentation.
The shifted Lu–Ye bounds and M(14) = 8 are prior results. See the
[combined manuscript](../paper/) for the corrected comparisons.

The [combined paper](../paper/main.tex) includes the exact dimensions at
16, 17 and 18 alongside the Fourier and construction results. Its five-row ternary computation
classifies all 30 width-eleven equivalence classes and excludes width
twelve. This is stronger than providing a single seed. The comparison to
Mow alone cannot establish priority for the classification.

## Claim-by-claim assessment

| Claim in this project | What the evidence supports |
|---|---|
| The three rules in Lemma 10 | All three are special cases on p. 96 of Mow. The revised lemma credits his theorems explicitly. |
| Alternating sign and ternary constructions | Mow describes combining transformations on p. 97 and in Figure 1. The program optimizes over splits within that framework. |
| Ternary detectors with 5 rows and 11 columns, or 6 rows and 14 columns | Neither size is given as a detector in Mow. Each exceeds his explicit all-height formula by one. The two matrices give 2,048 and 16,384 distinct subset sums. This is a strict improvement over a specified construction. Priority against all published constructions is unestablished. |
| β(Q₂₂) ≤ 12 and β(Q₂₇) ≤ 14 | Both follow immediately from Mow's Theorem 8 **once the 6×14 seed is supplied**. Both improve the classical formula and the shifted Lu–Ye comparison. The 5×11 seed is unnecessary for these two bounds. |
| Families at 5·2ᵏ and 6·2ᵏ rows | Applying known doubling to the two seeds. The excess over B(q)+1 is 2ᵏ−1. The existence of a better seed is the substantive input. |
| β(Q₂₉) ≥ 13 and at least 2,406,510 unresolved pairs for any twelve landmarks | The adaptive grid proof separates the two Jensen optimizations and gives 979,184 pairs. The ellipsoid improves the pair bound. Mow supplies no such lower bound. |
| Finite ellipsoid and harmonic corrections | Improve this repository’s lower bounds at n = 61, 238, 369, 374, 379, 570, 634, 737 and 792. The 379 calculation uses a signed cubic correction. The 792 calculation uses no parity gain. No systematic priority review of spherical harmonic methods outside this literature has been completed. |
| Uniform alphabet expansion and projected-sphere bounds | Mow discusses leading asymptotics and constructions. The explicit lower-order bound and finite projection estimates in this paper use different arguments. No matching proof was located in the sources reviewed. |
| The Fourier identity and change-of-measure inequality alone | Fourier orthogonality, a characteristic function and Jensen's inequality are standard. Evaluate novelty at the choice of test laws, the uniform expansion, the optimization comparison and the resulting certificates. |
| The 9×16 problem | The computation documented in [experiments/q16](../experiments/q16/) proves β(Q₁₆)=β(Q₁₇)=β(Q₁₈)=10. [Jung](https://doi.org/10.5281/zenodo.24978843) gives the ten-row upper bound at width sixteen and leaves the nine-row exclusion open. Lu–Ye already imply the upper bound at width seventeen via Mow. |
| A [9×17 binary matrix](../matrices/M17_le_9.txt) and [10×18 sign matrix](../matrices/beta_Q18_le_10.txt) | Direct subset sums certify M(17) ≤ 9, hence β(Q₁₈) ≤ 10 by the known augmentation. The lower bounds use the 9×16 exclusion. The OEIS approximation comment covers n ≤ 17. No claim of a first construction follows from that comment or from the comparison with Mow. |
| β(Q₂₆) ≤ 14, β(Q₂₉) ≤ 15 and M(14)=8 | Excluded from the paper's contributions. The two sign upper bounds follow from the earlier shifted table. |

## Primary-source check

The supplied six-page PDF is Wai Ho Mow, [Recursive Constructions of Detecting
Matrices for Multiuser Coding: A Unifying Approach](https://doi.org/10.1109/TIT.2008.2008139),
IEEE Transactions on Information Theory 55(1), January 2009, pp. 93–98.
The DOI is printed on p. 93 and matches the [Crossref record](https://api.crossref.org/works/10.1109/TIT.2008.2008139).
The matrix displays and Table I were read from the rendered pages. Plain
text extraction omits many symbols. The licensed PDF is separate from the
repository and submission archive.

Mow's bipolar matrices are our sign matrices. His binary matrices have
entries 0 and 1. The inputs are binary in both cases. Below S, T and C
denote achievable widths for signs, ternary and zero-one entries. In this
comparison a ≥ b ≥ 1.

| Mow | Application to the project |
|---|---|
| p. 93, eq. (3), p. 94, Table I, and p. 96 after Theorem 5 | B(q) counts all one-bits in 0 through q−1. The sign benchmark is B(q)+1. Table I lists a ternary bound for Chang. The text following Theorem 5 gives the all-height construction B(q)+q. |
| p. 95, Corollary 2 | Equal ternary blocks with an identity block give 2T(b)+b columns on 2b rows. Mow credits Cantor and Mills. |
| pp. 95 and 97, Theorems 3 and 10 | The sign width S(a)+S(b)+b−1 is already present. Mow attributes Theorem 3 to Khachatrian and Martirossian. |
| p. 96, Theorem 5 | T(a)+T(b)+b. Take the two right blocks D and −D, identity and zero as the auxiliary blocks, and zero padding. Their auxiliary difference has full rank modulo two. Permute the row blocks. |
| p. 96, Theorem 6 | C(a)+T(b) on a+b rows. This is the zero-one variant. The sign variant is Theorem 8. |
| p. 96, Theorem 7, eq. (8) | Adding one row and one column converts a zero-one detector to a sign detector. The converse for an arbitrary pivot is not implied. The project checks a stronger pivot condition for its binary projections. |
| p. 96, Theorem 8 | S(a)+T(b). Select signs in each row pair with prescribed half-difference D. |
| p. 96, Theorem 9 | S(b)+b−1 ternary columns. Set h=0 and H=I and move the distinguished row to the bottom. The rank condition holds. |
| p. 97, Figure 1 and discussion | Reusing outputs of several transformations is explicit prior art. |

## Can a different split recover the seeds?

Starting from a single entry, and using **only the three rules in Lemma 10**,
the optimal sign and ternary widths are exactly B(q)+1 and B(q)+q.
[Graham's inequality, as stated by Allouche and Stipulanti, Theorem 3.1](https://arxiv.org/pdf/2311.16806#page=3)
gives B(a+b) ≥ B(a)+B(b)+b. Substitution proves closure, while balanced
splits attain equality. The argument in Section 15 holds for every row count.
These are limits on constructions with specified inputs, not bounds on the
maximum possible detector.

| Rows | Type | Classical width | Certificate | Reason |
|---:|---|---:|---:|---|
| 5 | Ternary | 10 | [11](../experiments/finite-bounds/ternary_5x11.txt) | Direct subset sums |
| 6 | Ternary | 13 | [14](../experiments/finite-bounds/ternary_6x14.txt) | Direct subset sums |
| 12 | Sign | 21 | [22](../experiments/paired-rows/seeds/beta_Q22_le_12.txt) | 8+14 from six sign and six ternary rows |
| 14 | Sign | 26 | [27](../experiments/paired-rows/seeds/beta_Q27_le_14.txt) | 13+14 from eight sign and six ternary rows |

[The numerical audit](../experiments/finite-bounds/compare_mow.py) also
checks parameter inequalities through 256 rows for Mow's remaining templates.
For Theorem 1, the ternary invertible k×k matrix G has positive rank modulo
two. FG=0 modulo two and the rank hypothesis on the auxiliary columns
force s ≤ rank₂(F) ≤ k−1. Repeated application of Graham's inequality
gives B(km) ≥ kB(m)+(k−1)m. The zero-one benchmark is C(a)=B(a+1).
For Theorem 2 the check uses an m-row binary detector with a padded zero
row and an (m+1)-row ternary detector. Their benchmark widths add to
B(2m+2). The checks concern the indicated numerical rules. They do not
cover arbitrary shortening, special submatrices, independent starting
matrices or every construction from later work.

## Which improvements depend on the two ternary seeds?

Run `python3 experiments/finite-bounds/compare_mow.py` at the repository root.
The script optimizes over every split, compares the full solution with the
generator and saved table, and independently transcribes the Ψ row of
[Lu and Ye, Table 4](https://arxiv.org/pdf/2012.00396#page=13).
The shift comes from [Cáceres et al., Theorem 4.1](https://arxiv.org/pdf/math/0507527#page=4).
Table 4 ends at Ψ(Q₉₃), so its full shifted range includes β(Q₉₄).

| Starting data in addition to the one-entry detector | Gains in Q₃₀…Q₉₃ | Gains in Q₃₀…Q₉₄ |
|---|---:|---:|
| None | 0 | 0 |
| Repository 9×15 sign certificate alone | 16 | 17 |
| All six sign certificates without the ternary seeds | 27 | 28 |
| Same six plus the 5×11 ternary seed | 29 | 30 |
| Same six plus the 6×14 ternary seed | 37 | 38 |
| Both ternary seeds without any of the six sign certificates | 35 | 36 |
| Original six and both ternary seeds | 40 | 41 |
| Replace 10×17 by 10×18 in the sign-only calculation | 30 | 31 |
| Updated six sign seeds and both ternary seeds | 41 | 42 |

With the updated sign seeds fixed, the two ternary seeds add **11**
dimensions beating the shifted benchmark, namely 49, 52, 54, 55, 57,
58, 61, 63, 66, 67 and 73. They also save another row at 56, where
the sign-only comparison already won. The width-eighteen seed adds
Q₄₁ to the earlier combined comparison and lowers the row count again
at Q₄₅. It improves the combined calculation at 31 widths through 1025.
Q₂₂ and Q₂₇ are outside Table 4 and use Tables 2 and 3. These figures
are comparisons to specified baselines, not counts of world records.

## What the broader search can establish

The review screened citing titles from [OpenAlex](https://api.openalex.org/works?filter=cites:W2144894789)
and [Semantic Scholar](https://api.semanticscholar.org/graph/v1/paper/DOI:10.1109/TIT.2008.2008139/citations?fields=title,year),
and searched under coin weighing, detecting matrices, dissociated subsets,
hypercube metric dimension, uniquely decodable signatures and overloaded
CDMA. The two indexes returned 23 and 25 records respectively, with
overlap. These were discovery lists, not 48 full-text reviews.

- [Kulhandjian et al., Tables 2 and 3](https://arxiv.org/pdf/1806.03958#page=4)
  survey sign and ternary families. Their power-of-two ternary table
  cannot establish priority at heights five and six.
- [Bshouty, Section 2](https://www.cs.mcgill.ca/~colt2009/papers/004.pdf#page=3)
  uses Fourier representation for construction and recovery.
  [Steinerberger, Theorem 1](https://arxiv.org/pdf/2208.12182#page=2)
  already uses a scalar squared-cosine integral for distinct subset sums.
  [Gu, Theorem 1.2](https://arxiv.org/pdf/2610.26970#page=2)
  treats nonnegative integer vectors with dimension fixed.
- The reviewed texts do not identify a prior occurrence of the fixed-grid
  separation for 12×29, the uniform expansion with the displayed constants,
  or the two ternary widths. This is a scoped finding. The search cannot
  rule out a different formulation, an unindexed work, or a consequence
  of an unavailable paper. The article therefore proves explicit inequalities
  and credits the recursive framework without asserting worldwide priority.
