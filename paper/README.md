# Entropy Bounds and Exact Values for the Metric Dimension of Hypercubes

[Paper](main.pdf) · [Review checks](REVIEW.md) · [LaTeX](main.tex) · [Bibliography](references.bib) · [Source with proof files](arxiv.tar.gz) · [arXiv fields](metadata.txt)

A **landmark** is a fixed guess. For example, the guess `0010` tells
you that the hidden string `0111` differs from it in two positions.
The question is how many guesses, all chosen in advance, distinguish
every possible hidden string.

## Reading the proof

1. Section 1 compares the Fourier and entropy bounds, explains the covering
   argument and states the five exact values. Figure 1 shows how two distances
   recover the mismatch counts in two blocks.
2. Section 2 converts landmarks to sign matrices, counts unresolved pairs
   by the support of a relation and gives the weighing certificates.
3. Section 3 proves the exact values through dimension 18. Figure 2
   shows which argument applies for each closest-pair distance.
   For distant pairs, Walsh inversion leaves three cases. Section 3.5
   gives the covering argument. The end of Section 3 explains why some pairs in dimension 18
   are distinguished by just one landmark and transfers the collision bounds
   to coin weighing.
4. Section 4 derives the Fourier integral and two asymptotic lower bounds.
   It also shows why a single Jensen estimate based on a common sampling
   law or on pairwise landmark distances cannot improve the Fourier constant.
   Section 4.5 uses the columns of the guess matrix to choose an input law,
   saving one more bit in the denominator.
5. Section 5 gives finite lower bounds using projections of spheres,
   discrete measures, deformations and a degree-four harmonic correction.
   Figure 3 compares the three tests for twelve landmarks in dimension 29.
   Section 5.5 shows why parity entropy gives a lower bound of 12
   and the Fourier test raises it to 13 for the same dimension.
6. Section 6 uses ternary matrices to construct resolving sets for
   dimensions 22 and 27.
7. Section 7 discusses open problems, including dimension 19.

Appendices A–D cover the ternary classification, earlier certificates,
enumeration details and the symmetry restriction in dimension 19.
Appendix E follows the four finite tests in Section 5 and derives the
second-order constant for the paired entropy estimate of Pad et al.
Appendix F specifies the scope of verification. Appendix G proves the
two limitations, derives the higher-order expansion and estimates the
excess collision probability for random matrices. Appendix H proves the
finite entropy estimates. Run `python3 entropy/spectral.py` from the
extracted archive's `anc` directory to check the rational inequalities
and the [combined table](../experiments/column-entropy/improved.csv).
The [search notes](supplement.md) describe the 18-cube search and
reproduce the four earlier certificates.

The [Lean files](../experiments/q16/lean/) check upper-bound certificates
and selected reductions. The global exclusion and finite Fourier
certificates use computer-assisted enumeration or exact numerical
enclosures, as described in the paper. The [prior-art audit](../preprint/NOVELTY.md),
[Fourier explanation](../preprint/FOURIER.md), and
[claim-by-claim literature audit](LITERATURE.md) record scope and attribution.

## Where the comparisons come from

- [Hertz, Tables 1 and 2](https://www.gerad.ca/~alainh/Hypercubes.pdf#page=8)
  lists 10 at dimensions 16 and 17, then 11 at dimensions 18 and 19.
  [Jung, version 1.0.2](https://zenodo.org/records/24978843) supplies a
  10×16 detector and leaves the 9×16 exclusion open.
- [Mow, p. 96](https://doi.org/10.1109/TIT.2008.2008139) gives the
  binary-to-sign augmentation in Theorem 7, equation (8), and the
  paired construction used in Appendix A in Theorem 8.
- [Lu and Ye](https://arxiv.org/pdf/2012.00396) supply the weighing
  identity in Theorem 3.4, the folded-cube identity in Lemma 4.2 and
  the numerical comparisons in Tables 2 and 3. Their numbering here
  refers to the arXiv version.
- [Stufken and Tang, Table 3](https://arxiv.org/pdf/0708.1908#page=17)
  give five classes with one row distinguished. The paper explains
  how allowing that row to change leaves three classes.

## arXiv submission

Use [arxiv.tar.gz](arxiv.tar.gz) for the [TeX source submission](https://info.arxiv.org/help/submit_tex.html).
Select pdfLaTeX and `main.tex`. The archive has a compiled `main.bbl`,
the BibTeX database and a separate [ancillary directory](https://info.arxiv.org/help/ancillary_files.html)
for source code, instructions and certificates. The PDF is for reading.
The checks run locally. Producing the article requires only the TeX files and bibliography.

The [submission fields](metadata.txt) come from the same TeX source and
build log. [math.CO](https://arxiv.org/category_taxonomy) fits the graph theory
and enumeration results. The author chooses the [distribution license](https://info.arxiv.org/help/license/index.html)
and confirms the byline, affiliation, declarations, and arXiv-generated preview.
The MIT notice in `anc` accompanies the software.

The main computational dependencies are the exhaustive Rust search and the exact or interval-checked Fourier computations. The
[replay record](../REPRODUCIBILITY.md) documents the full run.
The included Lean files prove selected reductions and certificates.

## Build and replay

From the repository root, run `./paper/build.sh`. This needs pdfLaTeX,
BibTeX, the plainurl bibliography style, titlesec, TikZ and the other packages named in the preamble, Rust 2021 on a 64-bit target,
Python 3.10+, Lean 4.34.1 and Z3. The build checks a newly unpacked
distribution before replacing the PDF and the archive. Its quick checks include
the 64 saved partition records. The build also repeats the full odd-order
symmetry exclusion for Q₁₉. [Preflight](preflight.py) checks
archive paths, internal documentation links, reference keys, title, author and
abstract before generating the submission fields. Follow the [reproduction guide](../REPRODUCIBILITY.md)
to regenerate the full computation.

In an unpacked archive run `pdflatex main.tex` three times at the top level
with the included bibliography. From `anc` run `python3 check_matrices.py`, then follow
the commands in the packaged `anc/README.md`. The Fourier scripts are under
`anc/finite`, while the enumeration and Lean scripts are at the ancillary
root or in their named subdirectories. The archive is a local build product.
No upload or submission is part of the build.
