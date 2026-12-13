# Exact Metric Dimensions of Hypercubes through Dimension 18

[PDF](main.pdf) · [LaTeX](main.tex) · [Bibliography](references.bib) · [Source with proof files](arxiv.tar.gz) · [arXiv fields](metadata.txt)

A **landmark** is a fixed guess. For example, the guess `0010` tells
you that the hidden string `0111` differs from it in two positions.
The question is how many guesses, all chosen in advance, distinguish
every possible hidden string.

## Reading the proof

1. [Sections 1–2](main.pdf#page=1) explain how guesses become matrix
   rows. One row represents one guess, and one column represents one bit
   position.
2. Section 3 gives two explicit weighing schemes. Adding a row and a
   column turns them into resolving sets for Q₁₅ and Q₁₈. Deleting columns
   gives the other three upper bounds.
3. Sections 4–6 prove that nine guesses cannot resolve Q₁₆. A pair of
   guesses splits the positions into those where they agree and those
   where they differ. If even the closest pair is far apart, five rows
   must be orthogonal. Counting their column types leaves three cases.
   The argument also recovers the [earlier eight-row result](../enumerate/).
4. Section 7 counts pairs of vertices that give identical answers. Any
   nine guesses in Q₁₈ leave at least 768 such pairs. The exact minimum
   remains open.
5. Section 8 explains [how the ten guesses for Q₁₈ were found](../experiments/q18/).
   Section 9 separates quick checks from full replays. The appendices
   cover the paired construction, earlier certificates and the integer
   arithmetic used in the programs. Appendix D gives the
   [odd-order symmetry restriction for Q₁₉](../experiments/q19/#odd-order-row-symmetries).

The [Lean files](../experiments/q16/lean/) check the upper-bound certificates
at width 18 and selected reductions. The global exclusion depends on the
Rust enumerations. The [prior-art comparison](../preprint/NOVELTY.md)
distinguishes the new calculations from the known augmentation, M(14)
and the shifted bounds at Q₂₆ and Q₂₉. The next case remains open here.

See the [claim-by-claim literature audit](LITERATURE.md) for the scope of the search,
method precedents and remaining priority questions.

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

The main computational dependency is the exhaustive Rust search. The
[replay record](../REPRODUCIBILITY.md) documents the full run.
The submitted Lean files prove selected reductions and certificates.

## Build and replay

From the repository root, run `./paper/build.sh`. This needs pdfLaTeX,
BibTeX, the plainurl bibliography style, the packages named in the preamble, Rust 2021 on a 64-bit target,
Python 3.10+, Lean 4.34.1 and Z3. The build checks a newly unpacked
distribution before replacing the PDF and archive. Its quick checks include
the 64 saved partition records. The build also repeats the full odd-order
symmetry exclusion for Q₁₉. [Preflight](preflight.py) checks
archive paths, internal documentation links, reference keys, title, author and
abstract before generating the submission fields. Follow the [reproduction guide](../REPRODUCIBILITY.md)
to regenerate the full computation.

In an unpacked archive run `pdflatex main.tex` three times at the top level
with the included bibliography. Run `python3 check_matrices.py` and the
commands in Section 9 from the directory named `anc`. The archive is a local
build product. No upload or submission is part of the build.
