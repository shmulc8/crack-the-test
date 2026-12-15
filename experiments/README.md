# Experiments and proof records

[Paper](../paper/main.pdf) · [Reproduction commands](../REPRODUCIBILITY.md) · [Research notes](../FINDINGS.md)

## Evidence used in the paper

| Directory | Question | Evidence |
|---|---|---|
| [q16](q16/) | Can eight landmarks resolve Q₁₄, or nine resolve Q₁₆? | Exhaustive exclusions, partition records and [selected Lean proofs](q16/lean/). |
| [q18](q18/) | How can ten landmarks resolve Q₁₈? | Construction, direct checks and classification of the 30 extremal five-row ternary matrices. |
| [finite-bounds](finite-bounds/) | How far do the Fourier bounds reach? | Numerical witnesses and [two-sided bounds](finite-bounds/bounds.csv) through dimension 1,025. |
| [paired-rows](paired-rows/) | How do small matrices give larger constructions? | Seeds, recursive constructions and certificates. |
| [q19](q19/) | What would a ten-landmark solution require? | Symmetry restrictions and searches of specific families. The exact value remains open here. |

## Earlier approaches

The [row-pair argument](row-pairs/) handles a subset of the cases later
covered by the full Q₁₆ proof. The [entropy experiments](entropy-reduction/)
include small proofs and incomplete searches. A timeout gives no lower bound.
The earlier [enumerator](../enumerate/) provides a separate proof for Q₁₄.

## What did we check exhaustively?

There are two separate questions.

**Can ten sheets work for 18 true-or-false questions?** Pick the
[ten sheets](../matrices/beta_Q18_le_10.txt) we found. For each of the
262,144 possible answer keys, write down the ten scores in order.
Every list is different. A single successful choice of sheets suffices.

**Could nine sheets work?** If so, fix the last two correct answers.
They now contribute a known number of points to each sheet. Subtract
those points to get nine sheets that work for 16 questions. So we
only need to exclude nine sheets on 16 questions.

The search covers every such set of sheets, grouping equivalent choices
together. For example, swapping the names of two questions everywhere
cannot create or resolve a tie. Flipping all answers on a sheet replaces
a score of s by 16−s, which carries the same information.

Choose the pair of sheets that agree most after allowing this flip.
They disagree in d positions, where d is between 0 and 8. To see why
the pair helps, suppose d = 3. On the 13 questions where they agree,
let the number of correct guesses be A. On the remaining three,
suppose the first gets B right. Then the scores are A+B and A+3−B.
Adding them gives 2A+3. That tells us A, and now we can recover B.
The two scores separate the questions into two blocks.

For d up to 6, the program lists all ways the other seven sheets can
look on the agreement block, up to symmetry, discarding any layout that
already ties there. It tests whether the other block can complete any
survivor. For d = 7 or 8 the rows must be almost balanced against one
another. The Walsh calculation gives just three possible starting
patterns of five rows, and the program checks their extensions.
[The case counts, proof and replay commands](q16/) explain
how coverage is checked. Every nine-sheet choice leaves at least 16
pairs tied on the 16-question quiz.

## Visual examples

Download [the collision example](q16/cube-collisions.html) or
[the four changes that resolve Q₁₈](q18/four-changes.html) and open the
HTML file in a browser. GitHub displays the source.
