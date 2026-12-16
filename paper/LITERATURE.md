# Priority and attribution for the hypercube manuscript

Review dated 13 December 2026 (Asia/Jerusalem). This audit covers the exact-dimension, collision-bound, Fourier and construction results in the [combined paper](main.tex). Appendix D was added after the initial search. A targeted follow-up for that result is recorded separately below. The [Fourier and construction novelty audit](../preprint/NOVELTY.md) covers the analytic and ternary results. A negative search result is provisional. The manuscript states the theorems directly and avoids claims of first discovery.

## Numerical results

| Claim | Comparison and recommendation |
|---|---|
| β(Q₁₄) = β(Q₁₅) = 9 | Already in [Cohen's earlier manuscript](https://oeis.org/A303735/a303735.pdf) and [A303735](https://github.com/oeis/oeisdata/blob/main/seq/A303/A303735.seq), whose exact list ends at 15 in the snapshot reviewed. Describe these as recovered. |
| β(Q₁₆) = β(Q₁₇) = 10 | [Hertz, Table 1](https://www.gerad.ca/~alainh/Hypercubes.pdf#page=8) already gives both upper bounds. The substantive step is excluding a 9×16 sign detector. Any wider detector restricts to 16 columns. [Jung v1.0.2, Sections 3–6](https://zenodo.org/records/24978843) supplies a 10×16 witness from Cohen's 9×15, with small refutations at 3 through 9. He explicitly leaves 9×16 open. No earlier exclusion located. |
| β(Q₁₈) = 10 | [Hertz, Table 2](https://www.gerad.ca/~alainh/Hypercubes.pdf#page=8) gives 11. The new input on the upper side is the [9×17 binary certificate](../matrices/M17_le_9.txt), equivalently sufficient via augmentation for a 10×18 sign certificate. The lower side uses the same exclusion as at 16. No earlier matching construction or equality located. |
| M(14) = 8, D(8) = 14 | [McKay's catalogue](https://users.cecs.anu.edu.au/~bdm/data/dissociated.html) gives D(7) = 12. His [2014 answer](https://mathoverflow.net/a/157651) reports more than four million 14-column examples at height eight and 160,445 examples of width 16 at height nine. Thus M(14) = 8 is old. Excluding width 15 at height eight follows from the 9×16 exclusion by augmentation. |
| M(15) = M(16) = M(17) = 9 | Widths 15 and 16 at height nine already follow by restriction from McKay. The 17-column witness and D(8) ≤ 14 settle all three. No claim that D(9) = 17. |
| Doubly resolving numbers Ψ and folded cubes | [Lu and Ye, Theorem 3.4, Lemma 4.2 and Table 2](https://arxiv.org/pdf/2012.00396#page=13) give Ψ(Qₙ) = M(n)+1 and the equality for odd folded cubes. Across **all** columns the best listed upper bounds on Ψ for n = 14,…,18 are 9, 10, 10, 11, 11. The present equalities at 15–17 and β(F₁₇) = 10 are consequences. |
| 19 and Appendix B | The bounds 10 ≤ β(Q₁₉) ≤ 11 leave the exact value open. [Cáceres et al., Theorem 4.1](https://arxiv.org/pdf/math/0507527#page=4) gives β(Qₙ₊₁) ≤ Ψ(Qₙ). [Lu and Ye, Table 3](https://arxiv.org/pdf/2012.00396#page=13) therefore already gives 14 at 26 and 15 at 29 as upper bounds. At 24 the same route gives 14, and the witness giving 13 was already in the earlier manuscript. No fresh priority claim for any of these examples. |

The reverse implication from an arbitrary sign detector to a binary detector with one fewer row and column is **not** used. The 9×17 matrix has its own injectivity check. The search for four-entry repairs concerns the single labelled starting matrix in the [supplement](supplement.md). It says nothing about the uniqueness of optimal detectors.

## What is distinctive about the proof?

| Step | Prior work and limit on the claim |
|---|---|
| Sign matrix and balanced differences | [Laird et al., Corollary 2.3](https://arxiv.org/pdf/1907.05974#page=5) explicitly attribute the sign-kernel criterion to [Beardon, Theorem 2.2](https://doi.org/10.1016/j.dam.2013.02.012). The attribution is checked through Laird et al. The full Beardon paper was not available for this check. [Miller, slides 11 and 19](https://sites.math.rutgers.edu/~zeilberg/expmath/VictorMillerFall2026.pdf) covers balanced detection, complements, XOR normalization and weight order. |
| Choosing a pair and restoring columns | A row with small support gives a necessary reduction by deleting the row and the columns it meets. The acknowledgments credit Miller for discussions of this reduction. The manuscript chooses **minimum projective distance** and gives the converse test for a specific completion. Every nonzero balanced difference from the added block must avoid Δ(A). The review did not find the complete near/far proof in [Miller's public source at df73ee1](https://github.com/algebravic/resolving/tree/df73ee1de294ab5702c7cbda4bdbba0cc48fab46). Overlap with unpublished work remains possible. |
| Enumeration and cliques | Orderly generation was used in the earlier manuscript and is reproduced by [Jung](https://zenodo.org/records/24978843). [Álvarez et al.](https://doi.org/10.1016/j.dam.2018.12.008) use clique extension for orthogonal rows. The relevant specialization here is to generate edges from missing balanced differences, check four- and six-column relations, and keep the total support budget at 12. |
| Orthogonal frames | [Stufken and Tang, Theorem 2 and Table 3](https://arxiv.org/pdf/0708.1908#page=17) give five ordinary array classes with a distinguished row. The manuscript allows a change of distinguished row, derives three projective types, and uses 41 sixth-row representatives. Fourier counting of partial Hadamard matrices has precedents, e.g. [de Launey and Levin](https://arxiv.org/abs/1003.4003) and [Davis](https://arxiv.org/abs/2603.30013). Do not claim Walsh inversion, a new general classification, or a new clique algorithm. The finite exhaustive reduction to the remaining triangles is the useful application. |
| Short collisions and covering | [Hertz, introduction](https://www.gerad.ca/~alainh/Hypercubes.pdf) describes earlier optimization of unresolved pairs. The exclusion here forces a relation on at most 12 columns. Enlarging smaller supports without increasing total cost and taking complements permits [Schönheim's Theorem I](https://msp.org/pjm/1964/14-4/pjm-v14-n4-p29-s.pdf) to give at least 12 six-sets at n = 18. Hence 12·64 = 768. The covering inequality is classical. The 14 December extension to three deletions also yields 4,224 pairs at 9×19 and the two-deletion case gives 320 at 8×16. These consequences have no separate priority or sharpness claim. The minimum 544 for 9×16 is restricted to minimum projective distance at least 7. An unrestricted example gives 368. |
| Construction machinery | [Mow, p. 96](https://doi.org/10.1109/TIT.2008.2008139), Theorem 7 equation (8) supplies the binary-to-sign augmentation. Theorem 8 supplies the paired construction. Using the total number B(k) of set bits in 0,…,k−1, the classical widths B(10) = 15 for nine binary rows, B(10)+1 = 16 for ten sign rows and B(5)+5 = 10 for five ternary rows are construction benchmarks only. Compare also the [reproduction script](../experiments/finite-bounds/compare_mow.py). |
| Ternary Appendix A | For binary inputs, changing 0/1 to ±1 preserves injectivity by affine rescaling. [Kulhandjian, D'Amours and Kulhandjian](https://arxiv.org/pdf/1902.09526#page=2) report widths 5 and 8 at heights 3 and 4. No prior matching determination of width 11 at height 5, its 30 classes or the support profile (12 classes at radius 5 and 18 at 6) was located. Priority here is less secure because related coding papers use different alphabets and terminology. The nonextension theorem concerns only the specified 5×6 and 5×11 paired family. |

### Comparison added 16 December 2026

[Peng and Wu, Section 9](https://hexagonmath.org/pdf/2612.00866v1#page=21) test whether a new coordinate introduces a difference that cancels a difference between existing responses. In the hypercube proof, the closest pair determines two blocks, and the differences must balance separately in each block. The cancellation test itself has precedent.

## Follow-up on Appendix D

A targeted search for symmetry groups, stabilizers, cyclic constructions, and automorphisms of hypercube resolving sets and detecting matrices located [Nikolić, Čangalović and Grujičić](https://rfos.fon.bg.ac.rs/handle/123456789/1688). The abstract describes the use of hypercube symmetries in a greedy upper-bound heuristic. Appendix D concerns a different question, the possible stabilizer of a single hypothetical 10×19 matrix under signed row permutations acting on its column pairs. The search did not locate this restriction elsewhere. This was a narrower follow-up, with limited full-text coverage. No priority claim is made for group-based symmetry reduction, Cauchy's theorem, or the use of column orbits. The result leaves both possible values for Q₁₉ open.

## Evidence and limitations

The strongest defensible contribution is the **combination** of a finite lower-bound proof at 16 with a matching construction through 18. The method uses established reductions. The search found no earlier proof combining the exact restoration test through distance six with the orthogonal-frame case at distances seven and eight. Absence of a match cannot certify originality of each step.

The [query log](search-matrix.csv) records the first page for each search, with no lower date cutoff. The general search used paper-search d438222, up to 25 results per query across arXiv, OpenAlex, Crossref, Semantic Scholar and Zenodo. Direct Zenodo searches replaced a CLI date parsing failure. Direct OpenAlex title searches used up to 100 results, with explicit singular/plural retries for rejected wildcards. Semantic Scholar returned HTTP 429 on multiple requests. Some arXiv responses were empty without diagnostic information. No CORE, DOAJ or Unpaywall credentials were used. Broad ranked searches are truncated.

There were 1,377 hits with repetition, 67 held out for date or metadata review, and 1,021 candidate groups after DOI and normalized-title grouping. Of these, 122 matched the title screen. These are discovery counts. Only the relevant sources and sections were read. Further checks used cited references, repositories, OEIS, MathOverflow and original texts, including the supplied Mow PDF. The [1964 Lindström entry](https://real.mtak.hu/189070/) is supported by the Hungarian Academy record, as is [Erdős and Rényi (1963)](https://real.mtak.hu/201439/). Bibliographic verification alone does not establish theorem content.

The Zenodo record for Jung v1.0.2 is dated 9 December 2026. The archived 10×16 witness agrees with his normalized extension and gave 65,536 distinct subset sums on direct enumeration. His separate nine-row example gave 9,216 unresolved pairs. The latter check is reproducible with `experiments/finite-bounds/near.py --jung-archive` and the versioned ZIP. No assertion here relies on his small SAT refutations.

The search is limited to records available at the review date, particularly for ternary signature codes and nonadaptive weighing. Unpublished work, non-indexed proceedings and unavailable full texts remain possible sources of overlap.

## Optimal sampling, 16 December 2026

Section 4.4 and Appendix G concern one Jensen estimate. The finite symmetric-grid minimax identity was already in Section 5. The continuous reduction uses the classical [Gibbs variational principle, Lemma 23](https://www.jmlr.org/papers/volume25/23-1360/23-1360.pdf). [Gu, Theorems 1.2 and 3.3](https://arxiv.org/pdf/2610.26970#page=8) optimizes a quadratic-form formula in fixed dimension. Here the number of rows grows and the common sampling law can have arbitrary dependence. The additional result concerns one law chosen from the labelled row Gram matrix, even after short ternary relations are excluded. The comparison matrices have explicit longer relations. The result leaves open methods using the column patterns.

The expected excess in Appendix G.4 is the sum in [Pad et al., Theorem 7](https://arxiv.org/pdf/0801.4706#page=12) minus the diagonal term. The appendix estimates its exponential rate and conditions on the absence of short relations. The search found no matching sharpness theorem for the two classes of sampling laws. This is a provisional comparison, with limited Semantic Scholar and Zenodo coverage.

## Sequential entropy comparison, 16 December 2026

[Pad et al., Theorem 6 and Appendix A](https://arxiv.org/pdf/0801.4706)
give the paired entropy comparison evaluated in Appendix E. Their
Theorem 7 also supplies the random-matrix sum used in Appendix G.
[Gu, Theorem 3.3](https://arxiv.org/pdf/2610.26970) optimizes a
quadratic-form estimate in fixed dimension. In Section 4.5 the number
of rows grows with the width and the input distribution depends on
individual columns through conditional bit probabilities. The limitations
in Section 4.4 apply only to the specified single Jensen estimates.
The 877 improvements compare two tables in this paper. They do not
establish priority over every published bound.
