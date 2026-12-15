# Checking a matrix

Run these commands from the repository root with Rust and Cargo installed.

```sh
cargo build --release --locked --bin verify
target/release/verify --count matrices/beta_Q18_le_10.txt
target/release/verify --count matrices/M17_le_9.txt
```

Both checks should print `nonzero ternary kernel vectors: 0`, meaning that
no pair of distinct inputs has the same answers. Lines beginning
with `#` are comments. Each remaining row describes one measurement.

| File | Entries | Interpretation |
|---|---|---|
| [beta_Q18_le_10.txt](beta_Q18_le_10.txt) | `+` and `-` | A landmark with bit 0 for `+` and bit 1 for `-`. The answer is the Hamming distance to the hidden string. |
| [M17_le_9.txt](M17_le_9.txt) | `0` and `1` | A weighing that includes exactly the coins marked 1. The answer determines how many of those coins are heavy. |

A matrix succeeds if distinct binary inputs always produce distinct answer
vectors. Equivalently, the only vector with entries −1, 0 or 1 that the
matrix sends to zero is the zero vector. The difference of any two inputs
has this form, and every such vector is a difference of two inputs.

The filenames give **upper bounds**. For example, `beta_Q18_le_10` means
ten landmarks suffice for Q₁₈. The [exhaustive proof](../experiments/q16/)
separately rules out nine. The [paper](../paper/main.pdf) explains how
adding one row and one column converts a weighing matrix into a sign matrix.

Other certificates include [seeds for recursive constructions](../experiments/paired-rows/seeds/)
and [larger examples](../experiments/paired-rows/certificates/).
See the [reproduction guide](../REPRODUCIBILITY.md) for verifier modes and limits.
