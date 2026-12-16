# Reproducing the results

The maintained executables are Rust. Cargo builds the main programs without
third-party crates. Python 3.10+ coordinates replays, checks small examples
and handles the exact analytic bounds. The Lean files use the pinned 4.34.1
toolchain and its standard library. The extra integer feasibility check
uses the Z3 command-line tool.

## Start here

Run these commands at the repository root.

~~~sh
cargo build --release --locked
target/release/verify matrices/beta_Q17_le_10.txt
target/release/verify matrices/beta_Q18_le_10.txt
target/release/verify matrices/M17_le_9.txt
target/release/verify --count matrices/beta_Q15_le_9.txt
python3 experiments/column-entropy/spectral.py
./test.sh
~~~

The first verification method enumerates candidate supports and signs by
solving parity equations. The optional count independently checks a matrix
of up to 16 rows and 30 columns by meet-in-the-middle. Both methods work
on signs and binary weighings. Exit 0 means valid, 1 means a collision,
and 2 means an input or verification error.

The suite checks the saved certificates, parity and integer controls,
small-instance enumeration, the earlier positive and negative examples,
the stored Q₁₆ partitions, the Q₁₈ extension tests, and the analytic tables.
It ends with `ALL CHECKS PASSED`. Use `CHECK_RUST=1 ./test.sh` for extra
ladder and partition tests. Neither mode repeats the expensive split search.

## Rebuild the combined paper

~~~sh
python3 paper/check_matrices.py
./paper/build.sh
~~~

The [paper directory](paper/) describes the TeX dependencies. The first
command checks the displayed matrices against their source files. The build
packages the enumeration, Fourier and sequential entropy code, compiles the
combined manuscript, then checks the unpacked archive, certificates, saved
proof records, finite Fourier witnesses, exact entropy inequalities, small controls and selected Lean
proofs. It omits the long enumeration runs described below.

## Fresh 9×16 proof

~~~sh
python3 experiments/q16/reproduce.py --frames --scalar
python3 experiments/q16/reproduce.py --run target/replay --jobs 6 --fresh
python3 experiments/q16/reproduce.py --verify-run target/replay
~~~

The [proof directory](experiments/q16/) describes what each program
establishes and how to distribute the 64 independent tasks. Checkpoint
verification compares files. A fresh run is required to repeat the computation.
The scalar test directly compares Hamming distances for 467,587,134 triples.

### Replay on 13 December 2026

All 64 parts were generated afresh on Apple silicon with rustc 1.100.0
(aarch64-apple-darwin), optimization and target-cpu=native. The split run
took about 54 minutes using 9 to 13 concurrent processes while other
computations were running. This is a wall time for one run, not a controlled
benchmark. The [combined record](experiments/q16/records/shards.txt)
contains the source digest and all per-part counters. The digest is
SHA-256 over all.rs, one zero byte and split.rs in that order.

All base counts and two fingerprints per level agreed with the older
implementation. The [support-limited totals](experiments/q16/records/totals.txt)
matched a separate calculation. Both the bit-mask and direct distance
checks of the far case found zero detectors. The McKay comparison also
matched all 118,485 reference orbits and verified that all 76,601 extra
orbits fail ordinary dissociativity. This last comparison tests the earlier
eight-row enumerator independently of the nine-row exclusion.

## Five-row ternary catalogue and Lean proofs

~~~sh
python3 experiments/q18/verify.py --full --python --repair
python3 experiments/q16/lean/check.py
python3 experiments/q18/blockers.py --lean --z3
~~~

The first command regenerates both independent ternary catalogues and
the paired and fixed-submatrix obstructions. It also repeats the row
and column searches and checks the new Q18 and M17 certificates. The last two check the
formal statements described in the [Lean guide](experiments/q16/lean/).
Complete search coverage still depends on the Rust implementations.

## Earlier 8×14 proof

~~~sh
./enumerate/run_8x14_audit.sh "$PWD/target/audit-8x14"
./enumerate/crossvalidate/run.sh /path/to/diff7_12.g6
~~~

The audit refuses an existing output directory. A bundle contains the
source, binary, environment, all ten logs, CHECK.txt and SHA256SUMS.
Validation requires zero solutions in each part and the common prefix
counts [0, 1, 6, 18, 143, 1082, 11364]. Historical C and Rust runs had
the same ten full node vectors. Current code uses Rust.

The [cross-validation instructions](enumerate/crossvalidate/) link to
McKay's dataset. The dataset is external and its SHA-256 is recorded in
[the comparison report](enumerate/crossvalidate/RESULT.md).

## Restricted Q₁₉ searches

The [Q₁₉ instructions](experiments/q19/) reproduce the retained-column
and orthogonal-row exclusions and the symmetry restriction in Appendix D.
The latter is reproduced by `cargo run --locked --release --bin odd19`.
These searches are independent of the exact values through dimension 18.
The quick suite checks the scalar comparison for the tenth-row filter. Run the full commands separately to cover every puncture.

## Evidence to retain

For a release, retain the source revision, raw logs, hashes, toolchain
versions, proof inputs, partition records, and independently checked
witnesses. The comparison of two implementations checks code-level
mistakes. Both can share errors in the mathematical reduction. No
third-party replication is claimed.
