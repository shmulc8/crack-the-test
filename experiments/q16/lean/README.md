# What Lean verifies

Use the toolchain specified by [lean-toolchain](lean-toolchain). From the
repository root, run

~~~sh
python3 experiments/q16/lean/check.py
python3 experiments/q18/blockers.py --lean --z3 --emit target/coverage
~~~

The first driver checks all Lean files and audits the axioms reported
for their main results. It rejects warnings, unexpected dependencies
and a deliberately corrupted witness. The second generates explicit Lean
and SMT-LIB statements for the thirty ternary representatives. Omit
`--emit` to use temporary files.

| File | Verified statement |
|---|---|
| [Split.lean](Split.lean) | Sign-to-bit dot products, splitting, the extension equivalence, row weight interval, and augmentation implication. |
| [Canonical.lean](Canonical.lean) | A smaller transformed prefix still beats the original list when its sorted completion interleaves new elements. |
| [Packing.lean](Packing.lean) | Zero comparisons in the concrete radices and modular widths, under the stated digit bounds. |
| [Walsh.lean](Walsh.lean) | The normalized integer moment equations force one of the three stated histograms. |
| [Upper.lean](Upper.lean) | The displayed 5×6 and 5×11 blocks and the resulting concrete 10×17 sign matrix have trivial ternary kernel. |
| [Upper18.lean](Upper18.lean) | The exact 9×17 binary and 10×18 sign certificates both have trivial ternary kernel. |
| [Branch.lean](Branch.lean) | For one specified 13-column base, every difference between two added columns has a balanced preimage. This excludes all 128³ ordered triples for that base. |
| Generated Coverage.lean | For each listed 5×11 matrix, every ternary five-vector has a signed preimage on at most five or six positions, according to its class. |

The width-eighteen generator reads both matrices. Lean checks the nine
adjugate identities by polynomial normalization and the divisibility
and size implications by integer arithmetic. Eight nested traversals
of the list [−1, 0, 1] cover the 6,561 possible free assignments.
The kernel reduces this Boolean table without axioms. Finally Lean
checks that each sign equation combined with the first gives a
binary equation on the seventeen nonpivot entries. The first equation
then fixes the third entry. The matrix theorems use only the standard
axioms listed by the checker. No external solver is needed for them.

The branch generator supplies witnesses. Lean uses `decide +kernel`
and proves coverage of all 3⁷ differences. The generated catalogue proof
uses the same approach on 30 × 3⁵ targets. The external Z3 runs check
that a smaller bound fails for one target per class. They are separate
from the Lean results.

Lean checks the concrete statements, including all displayed coefficients.
The reduction from arbitrary matrices to the chosen symmetries, the global
catalogue and the complete Q₁₆ search are still external to Lean. Neither
an input hash nor a process log is a kernel-checked proof.
