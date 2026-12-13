# Ten guesses suffice for eighteen questions

**β(Q₁₈) = 10** and **M(17) = 9**. The [ten sign rows](../../matrices/beta_Q18_le_10.txt)
give 262,144 different score lists. The [binary detector](../../matrices/M17_le_9.txt)
gives 131,072 different subset sums. The [Q₁₆ exclusion](../q16/) rules
out nine sign rows at every width at least sixteen by deletion. Eight
binary rows at width fifteen would give nine sign rows at width sixteen
by augmentation, so they cannot work at seventeen either.

The [short arithmetic check](minor.py) splits off nine pivot columns.
Of the 6,561 ternary assignments to the other eight positions, 61
pass one congruence modulo 100. Of those, 60 force a pivot coefficient
of magnitude two or three. The zero vector remains. The [Lean proof](../q16/lean/Upper18.lean)
checks both matrices, including the integer reduction and the finite test.

## How the detector was found

The [starting sheets](seeds/near64.txt) leave 64 pairs tied.
[Step through the four changes](four-changes.html) to see two real keys
separate. The four edits are a shortest route between the starting sheets and a working strategy.
The search replaced three whole columns at once.

With 0-based row indices, [repair.rs](repair.rs) drops every pair i < j
and keeps eight rows. It lists the ternary relations of those rows up to
sign. An unordered pair of replacement rows, each up to sign, retains
exactly the intersection of their masks of orthogonal relations. A retained
relation of support s contributes 2^(18−s) unresolved unordered pairs.
Scores stop at the incumbent of 64. Across the 45 choices of dropped
rows, all 386,550,005,760 candidate pairs, including repeats, fail to
improve the score. See [the individual results](records/repair.txt).

[columns.rs](columns.rs) instead keeps 15 columns. The sum of any signed
selection of up to four new columns lies in [−4,4] in every coordinate.
Precompute the old signed sums in this box, including zero. All ten
coordinates have the same parity, so two tables of 5¹⁰ entries suffice.
During insertion, check all ternary combinations of the previous new
columns with the latest one fixed positive. Reject any match in the old
table. Pruning works because appending columns cannot remove a relation
supported on the current columns.

The [first success](records/discovery.txt) removed questions **1, 13 and 14**
(one-based). In the original order, flip the answers at (sheet, question)
(3, 14), (4, 14), (6, 14), (7, 14), (7, 13), (7, 1). To obtain the stored
matrix, move questions 1, 13, 14 to the end in that order, negate the
first row and normalize the columns so this row is all negative. The
binary detector is obtained by making row 1 and column 3 positive, dropping
them and mapping negative signs to 1. This projection is checked separately.

### Exactly two shortest repairs

The six flips above reproduce the initial insertion order. Reordering
and orienting the same three inserted columns gives two ways to fix
the starting sheets with only four flips. Each pair in a row denotes
a sheet and a question, both numbered from one.

| First flip | Second | Third | Fourth |
|---|---|---|---|
| (3, 13) | (4, 14) | (6, 14) | (7, 1) |
| (3, 14) | (4, 1) | (6, 1) | (7, 13) |

[edits.rs](edits.rs) enumerates all changes affecting three or four
rows with a total budget of four entries. For each choice of affected
rows, enumerate relations left by the others. Each flip pattern gives
a mask of the relations that survive the new row. A successful repair
has empty intersection. The last row is checked up to 64 patterns at
once. No choice of changes on three rows works. Among 22,044,960
four-row patterns, exactly these two work. The two-row result covers
all remaining cases. See [the counts](records/edits.txt). Either
repair gives the stored ten-row strategy up to row and column signs
and column order. The displayed sequence of intermediate scores
uses the second repair.

## What about nineteen?

The [eleven-row certificate](../paired-rows/seeds/beta_Q19_le_11.txt)
and the Q₁₆ exclusion give **10 ≤ β(Q₁₉) ≤ 11**. Across all 816 ways of
retaining fifteen columns of the Q₁₈ detector, [the insertion search](records/extend19.txt)
finds 61,923 single extensions, 187,748 pairs, 818 triples and no quadruple.
These totals include repeated constructions across cores. This excludes
a width-nineteen detector containing any such core up to signed row and
column permutations. It leaves other detectors open.

## Exact ternary capacity at height five

A ternary detector here has entries −1, 0 and 1 and **binary inputs**.
The largest possible width at height five is **T(5) = 11**. There are
**30 equivalence classes** at width eleven under permutations and
negations of rows and columns. The [catalogue](catalogue.txt) gives all
30 representatives. It alternates a line of column IDs and five sign
rows, using 0 for a zero entry.

The [enumerator](catalogue.rs) chooses from the 121 nonzero ternary
five-vectors up to sign. A zero column, repeated column or opposite pair
would immediately give a collision. In balanced base three the positive
integers 1 through 121 give one orientation of every type. Sort by
decreasing number of nonzeros and then by the positive integer.
The group acting on these types has 5! × 16 = 1,920 signed row actions
after quotienting out simultaneous reversal of all signs.

Use increasing lists. Every prefix of an orbit-minimal list is itself
minimal, because inserting more elements in a smaller image cannot
increase any of its initial order statistics. The first element of a
minimal list must be the least type in its weight class. A reducing
image must contain that first type, so it suffices to test actions that
map a member of this class to it. The program applies the test through
depth six and again at the target. All intermediate extensions are tried
without further symmetry pruning.

At a six-column base A, tabulate all signed sums with coefficients
−1, 0, 1. A new column must avoid this table. Join two surviving columns
if both their sum and difference avoid the table. For each clique,
appending v also requires that v plus every ternary sum of the previously
appended columns avoid the table. This test is exact by taking the last
nonzero coefficient of a relation positive. Ignore branches without
enough remaining columns. Base 13 is sufficient because a comparison
uses at most twelve columns, so reducing a zero successively modulo 13
forces each digit to vanish. The maximum absolute index is 371,292.

| Target | Four-column prefixes | Six-column bases | Full lists before final symmetry test | Classes |
|---:|---:|---:|---:|---:|
| 11 | 5,131 | 1,320,609 | 108 | 30 |
| 12 | 5,044 | 1,253,260 | 0 | 0 |

The target affects prefix counts because a prefix needs enough larger
types to reach the target. As a cross-check of the width-twelve exclusion,
[independent_lift.py](independent_lift.py) tests all 243 possible added
columns for each of the 30 width-eleven representatives. It also checks
all 2,048 subset sums and equivalence under all 1,920 row actions.

An [independent enumeration](alternate.rs) changes the type ordering
and cuts after five columns. It uses a base-16 table modulo 2²⁰.
The 85,502 prefixes led to 324 full lists before the symmetry check.
It found the same 30 classes, compared under all 1,920 row actions.

## How short is the obstruction?

For a listed detector D, consider the largest, over all 243 ternary
vectors v, of the smallest number of nonzero entries in a solution to
Dy = v with y ternary. This number is **five for 12 classes and six
for 18 classes**. Adding any new column therefore creates a relation
using at most seven positions. The bound is attained.

[blockers.py](blockers.py) takes minimum-support preimages from the Rust
enumerator and checks each coefficient and image. Lean verifies coverage
of all 243 targets per listed matrix via reduction in the kernel.
Z3 independently checks that a smaller bound fails on a selected worst
target per class. This separates the explicit coverage proof from the
enumeration of the list of all maximizers.

## Why a paired 10×17 detector cannot be extended

Take a 5×6 sign detector A and a 5×11 ternary detector D. Repeat the
five rows of A. Give the other eleven columns half-difference D and
half-sum Z between the two row blocks. Z has zeros on the support of D
and independently chosen signs elsewhere. This includes all fills of
the zero entries in [Mow's Theorem 8](https://doi.org/10.1109/TIT.2008.2008139)
at these dimensions. Detection follows by subtracting paired rows,
recovering the last eleven inputs, then using A to recover the first six.

Now append a sign column with half-difference d and half-sum u.
The extension fails exactly when some ternary vectors x,y satisfy

    D y = d,       A x = u − Z y.

Indeed, the pre-existing columns detect, so a nonzero relation must use
the new column, whose coefficient may be fixed to −1. This is also a
test of extensions that do not preserve the paired construction.

Normalize D by signed permutations applied simultaneously to the row
pairs and by column operations. This may change A and Z, so both must
range over all possibilities for each canonical D. For A, orient each
column by one sign and enumerate all 6-subsets of 16 types. Exactly
1,936 detect. Across the 30 choices of D there are 7,296 fills of Z.
There are 512 last columns up to sign. This gives
**1,936 × 7,296 × 512 = 7,232,028,672 trials**, allowing equivalent
matrices to repeat. Zero extend. This proves the claimed obstruction
even after arbitrary signed permutations of the original ten rows.

[pair18.rs](pair18.rs) stores, for each target vector, a bitset of
surviving A choices. [The Python check](independent_lift.py) enumerates
disjoint subsets with the opposite normalization, uses base 32, and
keeps the complementary bitsets. Both reject every trial.

## A different obstruction for three fixed 9×15 submatrices

No 10×18 detector contains any of the following up to signed permutations.

* [Original 9×15 certificate](../../matrices/beta_Q15_le_9.txt)
* [Close-pair example](seeds/close.txt)
* [Deletion from a one-relation example](seeds/deletion.txt)

[lift18.rs](lift18.rs) adds an arbitrary tenth row on the 15 old
positions, up to its sign. Normalize each new column to have last
entry positive. For each of the 2¹⁴ row choices test singles, then
pairs, then triples from 512 column types. Index all 3¹⁵ signed sums
on the nine old rows, retaining only those in [−3,3] in every coordinate.
No larger value can equal a signed sum of three new columns. All nine
coordinates share a parity, so a parity bit and two bits per coordinate
suffice. A match must also have the required tenth signed sum.
Up to sign the last coefficients are +, ++ or +−, and +++ or one
of the three permutations of ++−. This exhausts all possibilities.
The three tests reach 3,562, 7,236 and 11,265 triangles respectively.
None passes the triple tests.

## A ten-row near miss

[The example](seeds/near64.txt) separates 262,016 of the 262,144 keys
individually. The other 128 keys form 64 pairs. Checking the keys directly
gives one nonzero ternary relation up to sign, with support twelve.
A detecting matrix would need no such relation.

## Reproduction

Use Python 3.10+ and a Rust compiler supporting the 2021 edition.
From this directory run

~~~sh
python3 verify.py
python3 verify.py --full --python --repair
python3 blockers.py --lean --z3
~~~

The default checks individual representatives, tests nonextendibility,
verifies the stored totals and reruns the Rust paired and fixed-submatrix
searches. The full command also regenerates both catalogues and repeats
the paired obstruction with the separate Python method. The --repair
option replays the two-row search, the three-column discovery and the
width-nineteen extension test. It can be used separately. Raw enumeration
commands are available for partitioning by four-column prefix index.

~~~sh
rustc --edition=2021 -O catalogue.rs -o /tmp/q18-catalogue
/tmp/q18-catalogue 11 6 1 0
/tmp/q18-catalogue 12 6 1 0
~~~

The last two arguments are the number of partitions and a zero-based
index. Levels below four and the global frontier size repeat in each
partition. Sum counts from depth four onward. Preserve all matrix lines.
The reported computations are research results subject to code review.
The comparison to Mow is specific to the stated block family.
