# What a ten-landmark solution for Q₁₉ would have to change

**10 ≤ β(Q₁₉) ≤ 11.** The [lower bound](../q16/) follows by deleting
columns. The [eleven-row witness](../paired-rows/seeds/beta_Q19_le_11.txt)
gives the upper bound. The following computations restrict possible
ten-row solutions. They leave other families unexamined.

## Odd-order row symmetries

[Appendix D](../../paper/main.pdf) proves a necessary condition on all
10×19 solutions. A symmetry is a signed permutation of the rows preserving
the set of columns up to individual signs. **The symmetry group must have
order a power of two.** This includes groups of order one. It does not
imply that a detector exists.

By Cauchy's theorem, an odd prime divisor would give an element of order
3, 5 or 7. Row sign changes reduce this element to an ordinary permutation.
A column fixed up to sign is then constant on each cycle. The [Rust
replay](odd.rs) checks the small 4×6 and 6×9 exclusions used to bound the
number of fixed columns. It also checks all 143,136 seven-cycle cases.
The five-cycle argument is given in the paper.

For order three, columns that move come in triples. Each triple has six
ordered differences. A vanishing sum using at most one difference from
each of several triples gives a relation among distinct columns.
The difference sets depend only on the moving rows. With one rotated
group of three rows we can retain at most one triple of columns, and
with two groups at most three. With three groups we enumerate difference
sets up to 432 permutations, then restore every possible choice of columns.

| Moving triples | Canonical lists of difference sets | Choices of triples | Detecting choices before adding fixed columns |
|---:|---:|---:|---:|
| 5 | 3,691 | 480,992 | 126,984 |
| 6 | 373 | 62,080 | 0 |

In the five-triple case, testing all 58 possible detecting sets of four
fixed columns gives 7,365,072 trials with no detector. The large searches
share [the parity checker](../../verification/parity.rs). Unit tests
compare it with explicit subset sums on small examples and check the
two-cycle enumeration without the symmetry shortcut.

## Keeping columns from the Q₁₈ solution

Normalize columns up to negation. A detector has no duplicate normalized
columns, since two equal or opposite columns give a ternary relation.
Keep any 14 columns of the [known solution](../../matrices/beta_Q18_le_10.txt).
The [insertion search](../q18/columns.rs) counts all ways to bring these
back to 18 distinct columns. Each completion is an unordered set of
four new columns, with the rows fixed.

| Completions to width 18 | Retained sets of 14 |
|---:|---:|
| 1 | 3,031 |
| 2 | 28 |
| 3 | 1 |

These are all 3,060 choices. If any retained set extended to width 19,
deleting any one of the five new columns would give five different
completions to width 18. The maximum observed is three. Thus a solution
can keep at most 13 of the original 18 columns, even after a common
signed permutation of the rows and independent column negations.

## Nine mutually distant rows

Write the projective distance between two sign rows as the smaller of
their Hamming distance and its complement to 19. Its maximum is nine.
**No solution can contain nine rows all at projective distance nine
from one another.** The tenth row in this test is unrestricted.

1. Orient each of the eight other rows to be at distance ten from the
   first. Their mutual distances are even and belong to {9, 10}, hence
   equal ten. Append a common entry. The nine length-20 rows are now
   mutually orthogonal. Deleting this coordinate recovers the original
   configuration up to allowed sign flips.
2. [The Rust search](orthogonal.rs) constructs prefixes of orthogonal
   rows. Make the first row positive by column flips. Every further row
   has weight ten in its negative positions. Take one of each opposite
   pair by fixing the final bit. Up to six rows, try every row permutation,
   orient each column with leading bit zero and translate one column to
   zero by row flips. Sorting removes column order. The numbers of
   representatives for two through six rows are 1, 1, 3, 2 and 8.
3. Append one row, then two compatible rows. At heights seven and nine
   a cheaper normalization chooses an anchor column, orients columns by
   majority and orders rows by the weights of incident columns. Tied
   signatures may leave repetitions. Every transformation is an allowed
   symmetry, and every possible deleted coordinate is tested next.
4. There are 90,398 retained nine-row arrays and 1,807,960 punctures
   counting repetitions. After deletion the all-positive row measures
   total weight. The other rows measure subset counts. For each
   [ternary relation](../../verification/parity.rs) with positive and
   negative supports P and N, discard tenth rows that take the same
   count on P and N. Fixing one bit up to complementation leaves 2¹⁸
   possible rows. The program groups them in blocks of 64. No row
   survives any puncture.

A separate, faster test gives more information if **all ten** rows are
mutually at projective distance nine. Append four mutually compatible
rows to each six-row prefix. This gives 6,199,568 choices before
puncturing. Enumerate disjoint equal-sized support pairs of sizes one
through five on each side, ordered by size, and intersect the lists of
relations for the four appended rows. A relation survives deletion
exactly when its support avoids the deleted coordinate. Every one of
the 123,991,360 punctures has a relation of support at most ten. This
forces at least 2⁹ = 512 unordered pairs of indistinguishable vertices.
The count includes repeated configurations, as in the nine-row test.

## Reproduce from the repository root

~~~sh
cargo test --locked --release --bin odd19
cargo run --locked --release --bin odd19
cargo build --locked --release --bin verify --bin repair18 --bin orthogonal19
target/release/verify --count experiments/paired-rows/seeds/beta_Q19_le_11.txt
python3 experiments/q19/cores.py
cargo test --locked --release --bin orthogonal19
target/release/orthogonal19 ten
target/release/orthogonal19 nine
~~~

The two orthogonal searches take no input files. They check the expected
frontier counts and fail on an uncovered puncture or surviving row.
The core replay uses six processes by default. Use `--jobs 1` for a serial run.
