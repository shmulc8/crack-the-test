# Exact Metric Dimensions and Detecting-Matrix Certificates for Hypercubes

[PDF](main.pdf) · [LaTeX](main.tex) · [Bibliography](references.bib) · [Source with proof files](arxiv.tar.gz)

This revision extends the Q₁₄–Q₁₅ manuscript through Q₁₈. The earlier
[eight-row enumeration](../enumerate/) remains a cross-check. The empty list
of fourteen-column bases in the [nine-row computation](../experiments/q16/)
proves the same exclusion within the revised argument.

## Reading the proof

1. The two binary matrices in Section 3 give all five upper bounds by
   adding a row and column and then deleting columns.
2. Sections 4–6 handle the lower bounds. A closest pair splits the columns
   into two blocks. If even that pair is far apart, five of the nine rows
   are orthogonal and Walsh inversion leaves three cases.
3. Section 7 bounds the distance between keys with identical scores.
   Its covering argument forces at least 768 unresolved unordered pairs
   for any nine landmarks on Q₁₈. This is a lower bound on the minimum.
   Section 8 explains [how the Q₁₈ certificate was found](../experiments/q18/).
   The appendices cover a restricted construction and earlier certificates.

The [Lean files](../experiments/q16/lean/) check the upper-bound certificates
at width 18 and selected reductions. The global exclusion depends on the
Rust enumerations. The [prior-art comparison](../preprint/NOVELTY.md)
distinguishes the new calculations from the known augmentation, M(14)
and the shifted bounds at Q₂₆ and Q₂₉. The next case remains open here.

## Where the comparisons come from

- [Hertz, Tables 1 and 2](https://www.gerad.ca/~alainh/Hypercubes.pdf#page=8)
  lists 10 at dimensions 16 and 17, then 11 at dimensions 18 and 19.
  [Jung, version 1.0.1](https://zenodo.org/records/24935772) supplies a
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

## Build and replay

From the repository root, run `./paper/build.sh`. This needs pdfLaTeX,
BibTeX, the packages named in the preamble, Rust 2021 on a 64-bit target,
Python 3.10+, Lean 4.34.1 and Z3. The build checks a newly unpacked
distribution before replacing the PDF and archive. Its quick checks include
the 64 saved partition records. Follow the [reproduction guide](../REPRODUCIBILITY.md)
to regenerate the full computation.

In an unpacked archive run `pdflatex main.tex` twice with the included
bibliography and `python3 check_matrices.py` at the top level. Run the
commands in Section 9 from the directory named `anc`. The archive is a local
build product. No upload or submission is part of the build.
