# Manuscript checks

[Reading copy](main.pdf) · [Submission source](arxiv.tar.gz) · [Proof guide](README.md) · [Prior work](LITERATURE.md)

## Fourier revision, 16 December 2026

The main text ends on page 26, two pages later than in the preceding 40-page version. Theorems 4.4 and 4.5 concern a single Jensen estimate. Appendix E derives the common-law expansion, treats integration rules and proves the pairwise-distance obstruction. The paper has 38 pages. The [11-page supplement](calculations.pdf) contains numerical proofs, implementation details, verification scope and the random-matrix estimate. The build checks numbered references in both directions. The expansion coefficients through order four agree with a separate rational computation by Lagrange inversion. The asymptotic arguments are mathematical proofs outside the Lean checks.

## Earlier review, 14 December 2026

The page and citation counts below refer to that earlier build.

### How to read the claims

The main result is Theorem 1.1. The exclusion of nine landmarks in dimension 16 and the ten-landmark construction in dimension 18 determine all three values from 16 through 18. The preliminary version established the two earlier values. Section 3 also counts pairs at distance at most twelve. Section 4 uses a Fourier integral to estimate the total collision probability. The integral identity explains the connection. The exclusion in dimension 16 still depends on enumeration.

For a critical reading, the most consequential questions are whether the two searches in Sections 3.2 and 3.3 exhaust the normalized cases, whether the growing-dimension expansion in Section 4 has a closer precedent, and whether the uniform numerical inequalities in Sections 5.2–5.4 are sufficiently explicit to reproduce independently.

## Checks on the 14 December revision

- **Printed constructions.** The nine matrices in the paper and supplement agree with the verifier inputs. A separate check extracted the two binary matrices and the ten sign rows from the typeset PDF. It verified all 16,384 and 131,072 binary subset sums respectively and counted distinct distance lists for every vertex in dimensions 14 through 18. All four older matrices matched [the preliminary PDF](https://oeis.org/A303735/a303735.pdf).
- **Collision examples.** Direct Hamming-distance counts reproduced 544 pairs for the restricted nine-row example, and 368 pairs for the unrestricted example. The latter has 356 classes of size two and four of size three. The covering recurrence gives 4, 40, 320 for eight rows and 16, 128, 768, 4,224 for nine. The last number implies a necessary condition for ten landmarks in dimension 19. It does not resolve that dimension.
- **Agreement blocks.** All 64 partitions were recomputed from the packaged Rust sources. Four were run individually and the remaining 60 with at most 12 concurrent jobs. Each checkpoint matched the [recorded counters and fingerprints](../experiments/q16/records/shards.txt) byte for byte. No completion survived. This is a repeat execution of the same algorithm, not an independent implementation.
- **Orthogonal frames.** The relation-mask search, minimum-cost search and direct Hamming check ran on the archive sources. The 41 six-row cases gave 467,587,134 triples, zero detectors, and a restricted minimum of 544. The direct test checks the same candidate space by a different test of resolution.
- **Finite Fourier bounds.** All 218 certificates and six unit tests passed. A separate floating-point comparison using the full binomial distribution agreed with the exact verifier. The comparison is strict in 999 of 1,006 dimensions. The seven exceptions are 22, 25, 28, 32, 35, 39 and 46. The reference is the first parity-conditioned entropy inequality in Section 4.1. The exact verifier supplies the proof. The floating-point check only tests consistency.
- **Ternary matrices and construction.** Both catalogue searches and the width-12 exclusion reproduced the recorded results. The paired-family check rejected all 7,232,028,672 trials, counted with repetitions. The separate search for changes to the specified starting matrix and the restricted extension checks also matched their records.
- **Additional checks.** The repository test suite passed. The archive build checked the odd-order symmetry exclusion, Lean proofs and Z3 tests. Lean covers selected lemmas, arithmetic and certificates. Correctness of the global exclusions still depends on the Rust programs, and the finite numerical bounds use integer and rational computations outside Lean.
- **Presentation.** The source package compiled to 35 pages with no unresolved references or overfull boxes. The 33 citation keys matched the compiled bibliography. The PDF title, author and abstract agree with the submission metadata. Only the TeX source and bibliography files changed inside the archive during this review.

## Attribution and limits

The paper distinguishes the earlier exact values from the results at 16–18. The preliminary version's claims at 26 and 29 are corrected in Appendix B. Section 2.3 identifies the earlier evidence for the weighing value at 14. The Lindström citation now points to the [1964 Hungarian Academy record](https://real.mtak.hu/189070/). The public preliminary version remains a separate historical document.

The review checked the bibliographic entries against available records and examined the relevant statements in primary sources where accessible. Section 4 distinguishes the scalar and bounded-vector subset-sum literature from the growing-row sign-matrix estimate. See the [search scope](LITERATURE.md) and [comparison with Mow](../preprint/NOVELTY.md). Neither the literature search nor the computational replay establishes worldwide priority. The review included AI-assisted proof checks and is not external peer review.

## Files reviewed

These SHA-256 digests identify the [audited revision](https://github.com/shmulc8/crack-the-test/tree/837700d/paper). Later revisions added the coin-weighing and single-landmark consequences and three explanatory figures. The current PDF and source archive therefore have different digests.

~~~text
8b5dce4fdd56ed9d2657f0802a80b55f7a73459cc8689739bbde631fc67ae9bd  main.pdf
e395b59c0eb426bb45efe7f13e1a483dbb5203a1c3928385a9f095e2e9cb9c10  arxiv.tar.gz
e4a60c505a025e417eb387306d6a1b3ddf3bbbe2c0d97edb44663d10115fba1d  main.tex
~~~
