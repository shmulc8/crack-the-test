# Collision bounds for detecting sign matrices and the metric dimension of hypercubes

[Read the sixteen-page preprint](main.pdf) · [LaTeX](main.tex) · [Source archive with checks](arxiv.tar.gz)

This is a separate manuscript from the earlier [exact-value paper](../paper/main.tex).
It is staged locally for author review. No external upload is part of the build.

The [novelty audit](NOVELTY.md) compares the actual theorems of Mow with
Section 8 and separates the impact of the two ternary seeds from the earlier
constructions. The [Fourier explanation](FOURIER.md) works through a
two-bit example before deriving the Q₂₉ pair count.

## What the paper establishes

- Theorems 1 and 4 give an explicit expansion for sign measurements as q/n tends to zero. The second-order constant in the binary logarithmic denominator changes from log₂(πe/8) in the parity-entropy estimate to log₂(π/4). The proof is uniform in the input alphabet size.
- Theorem 6 identifies the optimum of a matrix-independent Jensen bound on a fixed grid. In the 12×29 case its rigorous upper estimate is below the detection threshold. A matrix-dependent law uses odd inner products to cross the same threshold. This establishes 13 ≤ β(Q₂₉) ≤ 15. Corollary 8 counts at least 979,184 unresolved pairs. Corollary 9 strengthens this to **2,406,510** by a continuous deformation.
- Projected spheres supply five rational finite exclusions. Sections 6 and 7 add nine more. The [ellipsoid](../experiments/finite-bounds/ELLIPSOID.md) uses parity classes of rows. The [harmonic test](../experiments/finite-bounds/HARMONIC.md) handles a multiple of four even if the rows are orthogonal. The ancillary verifier reports 999 strict improvements over parity entropy for 20 ≤ n ≤ 1025. This comparison concerns a defined inequality.
- Two ternary detectors are strictly wider than augmenting an optimal sign matrix with unit columns at heights five and six. They give β(Q₂₂) ≤ 12, β(Q₂₇) ≤ 14 and two families by doubling. The accompanying [larger table](../experiments/finite-bounds/) and [exact Q₁₆ and Q₁₇ computation](../experiments/q16/) are separate repository results.

## Rebuild and test

From the repository root, run `./preprint/build.sh` with Python 3.10+ and a TeX installation including pdfLaTeX, Latin Modern, microtype, amsmath and hyperref. The script stages only the source and ancillary files, unpacks the new archive in a temporary directory, compiles three times and runs the tests before replacing the output files. To check the numerical proofs from an unpacked archive, run the following in its root.

    cd anc
    python3 test_fourier.py
    python3 verify.py

The proofs use integers or exact fractions. Floating-point comparisons in the unit tests are sanity checks only. The main verifier checks both seeds by enumerating subset sums, reproduces the small sign exclusions, and checks all finite Fourier witnesses. The archive requires no network access. The wider repository suite is run separately with `sh test.sh`.

## Prior work and limits of the comparison

Each source is tied to a specific use below. arXiv references use the preprint versions. No global priority or optimality claim is intended.

| Source | Location and use |
|---|---|
| [Cáceres et al.](https://arxiv.org/pdf/math/0507527#page=4) | Theorem 4.1 with β(K₂)=1 gives β(Qₙ) ≤ Ψ(Qₙ₋₁). |
| [Erdős and Rényi](https://real.mtak.hu/201439/) | Academy repository record and [original paper](https://www.renyi.hu/~p_erdos/1963-12.pdf), §4 on detecting matrices. |
| [Gu](https://arxiv.org/pdf/2610.26970#page=2) | Theorem 1.2 fixes the dimension and treats nonnegative integer vectors. It motivates comparison with Gaussian tests. |
| [Lindström](https://real.mtak.hu/189070/) | [Original article](https://real.mtak.hu/189070/1/cut_MATKUTINT_1964_1_-_2_pp195_-_207.pdf), volume 9, 1964, pp. 195–207. Historical background only. |
| [Lu and Ye](https://arxiv.org/pdf/2012.00396#page=13) | Table 2 gives Ψ(Q₂₁) ≤ 13. Table 3 gives 14, 15 and 15 for dimensions 25, 26 and 28. The shift gives the comparisons for 22, 26, 27 and 29. Their discussion before Table 2 already gives M(14) ≤ 8. The paper makes no claim to M(14). |
| [Mow](https://doi.org/10.1109/TIT.2008.2008139) | Full text checked, pp. 93–98. Theorems 9, 8 and 5 give Lemma 10 in order. Equation (8) gives the binary-to-sign augmentation. See [the detailed comparison](NOVELTY.md). |
| [Allouche and Stipulanti](https://arxiv.org/pdf/2311.16806#page=3) | Theorem 3.1 records Graham’s digit-sum inequality. It bounds the output widths under the three recursive rules with the one-entry initial detector. |
| [Bshouty](https://www.cs.mcgill.ca/~colt2009/papers/004.pdf#page=3) | Section 2 uses Fourier methods to construct and decode search matrices. |
| [Pad et al.](https://arxiv.org/pdf/0801.4706#page=9) | Binomial row entropy and subadditivity on pp. 9–10. The parity-conditioned benchmark is derived in the manuscript. |
| [Steinerberger](https://arxiv.org/pdf/2208.12182#page=2) | Theorem 1, a scalar squared-cosine integral for distinct subset sums. |

The mathematical and computational checks here include AI-assisted review.
Before submission the named author should independently read the proofs,
confirm attribution and disclosure, and evaluate the remaining priority questions.
The bundle has passed a local build. It has not been tested by arXiv's submission service.
