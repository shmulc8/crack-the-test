# Metric dimension of hypercubes

[Read the paper (PDF)](paper/main.pdf) · [Proof guide](paper/) · [Reproduce the results](REPRODUCIBILITY.md) · [Browse experiments](experiments/)

How many guesses do you need to identify a hidden binary string if you
choose all your guesses in advance and learn only the number of mismatches
for each? Each guess is a **landmark**. For strings of length *n*, the
minimum number of landmarks is the metric dimension β(Qₙ).

## Exact values

| String length | Minimum landmarks | Why fewer fail | Why this many work |
|---|---:|---|---|
| 14 and 15 | **9** | [Eight landmarks fail in dimension 14](experiments/q16/) | [9 × 15 matrix](matrices/beta_Q15_le_9.txt) |
| 16, 17 and 18 | **10** | [Nine landmarks fail in dimension 16](experiments/q16/) | [10 × 18 matrix](matrices/beta_Q18_le_10.txt) |

Deleting a coordinate from a working set of guesses preserves identification
on the shorter strings. Each row of the table therefore needs just one
impossibility proof at the shorter length and one construction at the longer length.

In dimension 18, removing any one of the ten landmarks leaves at least
768 pairs indistinguishable. The [proof in Section 3](paper/main.pdf)
also shows why at least 7,680 pairs depend on a single landmark.
[Dimension 19](experiments/q19/) remains open here, with 10 ≤ β(Q₁₉) ≤ 11.

## Check a certificate

From the repository root, with stable Rust and Cargo installed, run

```sh
cargo run --locked --release --bin verify -- --count matrices/beta_Q18_le_10.txt
```

The verifier reports `nonzero ternary kernel vectors: 0` and
`VALID certificate: beta(Q_18) <= 10`. The [matrix guide](matrices/)
explains the file formats and how to verify the weighing certificates.

For the full test suite, run `./test.sh` with Python 3.10+ and Rust.
It checks saved records and small controls. The expensive enumeration
runs separately. See the [reproduction guide](REPRODUCIBILITY.md) for
the commands, [recorded checks](paper/REVIEW.md) for their scope and
[Lean proofs](experiments/q16/lean/) for the formalized parts.

## Bounds and constructions

Section 4.5 of the [paper](paper/main.pdf) chooses a distribution on hidden
strings one bit at a time, using all the fixed guesses. This gives the lower
bound **2n / (log₂ n + log₂(π/8) + o(1))**, reducing the Fourier denominator
constant by one bit. The [combined table](experiments/column-entropy/improved.csv)
improves the Fourier lower bound in 877 of the 1,006 dimensions from 20
through 1,025. For example, the bound rises from 24 to 25 at dimension 72
and from 211 to 215 at dimension 1,025.
[Reproduce the comparisons](experiments/column-entropy/).

The [Fourier argument](preprint/FOURIER.md) bounds the probability that
two strings have the same distance vector. In dimension 29, any twelve
landmarks leave at least 2,406,510 unordered pairs unresolved, so at least
thirteen landmarks are necessary. The [Fourier baseline and construction upper bounds](experiments/finite-bounds/bounds.csv)
cover dimensions 16 through 1,025.

<!-- CURRENT_RESULTS:BEGIN -->
As of **2026-12-13**. Exact β(Q_n) for n=1..18: `[1, 2, 3, 4, 4, 5, 6, 6, 7, 7, 8, 8, 8, 9, 9, 10, 10, 10]` (index n starts at 1).

Each certificate gives an upper bound. In the quiz interpretation, a strategy uses q fixed guesses and one deduced final submission (q+1 attempts). These bounds may not be optimal.

| n | bound from the cited literature | certified statement | certificate | guaranteed attempts |
|---:|---|---|---|---:|
| 22 | 13 (Cáceres et al. and Lu–Ye) | `beta(Q_22) <= 12` | [Matrix](experiments/paired-rows/seeds/beta_Q22_le_12.txt) | 13 |
| 24 | 14 (Hertz 2020; Lu–Ye 2022) | `beta(Q_24) <= 13` | [Matrix](matrices/beta_Q24_le_13.txt) | 14 |
| 26 | 14 (Cáceres et al. and Lu–Ye) | `beta(Q_26) <= 14` | [Matrix](matrices/beta_Q26_le_14.txt) | 15 |
| 27 | 15 (Cáceres et al. and Lu–Ye) | `beta(Q_27) <= 14` | [Matrix](experiments/paired-rows/seeds/beta_Q27_le_14.txt) | 15 |
| 29 | 15 (Cáceres et al. and Lu–Ye) | `beta(Q_29) <= 15` | [Matrix](matrices/beta_Q29_le_15.txt) | 16 |

`M(14) = 8` is exact; its certificate is [`matrices/M14_le_8.txt`](matrices/M14_le_8.txt).

[`M(23) <= 12`](matrices/M23_le_12.txt) follows from a binary projection of the Q₂₄ matrix. The direct check covers all 8,388,608 subset sums.

The ternary lifts also certify [`M(21) <= 11`](experiments/paired-rows/seeds/M21_le_11.txt) and [`M(26) <= 13`](experiments/paired-rows/seeds/M26_le_13.txt).

The [sign-only paired-row construction](experiments/paired-rows/) improves the shifted Lu–Ye Table 4 comparison in **30 dimensions** from Q35 through Q93. The [coupled sign and ternary table](experiments/finite-bounds/bounds.csv) raises that count to **41** over the same range. See the [prior-art audit](preprint/NOVELTY.md).

The [9×16 exclusion](experiments/q16/README.md) and the [14-coin certificate](matrices/M14_le_8.txt) determine the maximum widths of a nine-row sign matrix (**E(9) = 15**) and an eight-row binary matrix (**D(8) = 14**) with distinct subset sums. The weighing numbers [M(15)](matrices/M15_le_9.txt), [M(16)](matrices/M16_le_9.txt) and [M(17)](matrices/M17_le_9.txt) are all 9.
<!-- CURRENT_RESULTS:END -->

The Q₂₆ and Q₂₉ certificates realize bounds already implied by the
literature. The [literature review](paper/LITERATURE.md) and
[construction comparisons](preprint/NOVELTY.md) explain the benchmarks.

## Further reading

- [Paper source](paper/main.tex), [bibliography](paper/references.bib) and [source archive with proof files](paper/arxiv.tar.gz)
- [How the exhaustive search works](experiments/README.md) and [earlier enumeration proof](enumerate/ENUMERATION_PROOF.md)
- [Research notebook](FINDINGS.md) and [search methods](search/METHODS.md)
- [Machine-readable results](results.json) and [MIT license](LICENSE)

After editing `results.json`, run `python3 sync_results.py --write` to
refresh the table and `python3 sync_results.py --check` to verify it.
