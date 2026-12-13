# A close pair of rows limits a nine-row detector to 15 columns

Measure distance between two sign rows up to negation, i.e. take the smaller
of their numbers of agreements and disagreements. A 9×16 detector must
have **every pair at distance at least five**. Hence a nine-row detector
with a pair at distance at most four has at most 15 columns by deletion.
The [witness](witness_q9_n15.txt) has 15 columns and two rows at distance
two. This is a restricted extremum. The [subsequent exhaustive proof](../q16/) covers all remaining distances.

## Proof and computational assumptions

Negate a row if needed and flip columns to make the first selected row
all plus. Put the m agreements of the two rows in block A and the d
disagreements in B. In a ternary relation, the first two equations require
the coefficients to sum to zero separately in each block. On the remaining
seven rows, replacing signs by bits preserves these balanced equations.
The restriction to A, with a single initial row of ones, must be an 8×m
detector. Thus d ≤ 2 is impossible for 16 columns by the repository's
[8×14 exclusion](../../README.md).

For d = 3,4 enumerate all possible bases A at m = 13,12 respectively.
For each, build a graph on the 128 possible seven-bit columns. Join u and v
if u−v cannot be written as a balanced ternary sum of A's bit columns.
The columns of B must be distinct and pairwise adjacent. A represented
difference would give a ternary relation by using coefficients −1 and +1
on u and v in B. This is only a necessary condition, which suffices here.

The Rust enumerator orders distinct column types, including zero by
translation. Its default symmetries are complements and permutations of
the seven lower rows. These preserve the graph up to relabeling, since in
a balanced sum a complement merely negates the corresponding coordinate.
The distinguished leading row must stay distinguished. Leave row pivots
disabled. A lexicographically minimum full set has minimum prefixes,
since transforming a prefix to a smaller sorted list also decreases the
full list after sorting. The search rejects ternary dependencies and
prunes prefixes whose compatible candidates lack a clique large enough
to complete them. The source describes the search and its exact membership
tests. Completeness relies on this enumeration, as well as the graph check.

| m | Rust bases | Sum of edge counts | Max edges | Triangles | 4-cliques |
|---:|---:|---:|---:|---:|---:|
| 13 | 15,286 | 18 | 2 | 0 | 0 |
| 12 | 21,696,736 | 1,396,502,030 | 4,096 | 141,692 | 0 |

Each balanced nonempty sum up to negation is a pair of disjoint nonempty
masks of equal size. The checker considers 106,470 and 36,894 mask pairs
respectively per base. It stores both signs of every difference in the
ternary cube and counts cliques by intersecting lower-neighbor sets.
No triangle for m = 13 and no 4-clique for m = 12 exclude both cases.

## Reproduce

Run from the repository root with Cargo, Rust 2021, and Python 3. The
Rust checker uses `u128` for its bit sets. The 12-column run uses about 1.3 GB of
temporary disk space. Set THREADS to change the default of eight.
The script builds `holes.rs`, regenerates a complete log, checks
the final counts and graph totals, then verifies all 32,768 subset sums
of the sharpness witness. An optional second argument reuses an existing
complete log. Counts alone cannot authenticate an externally supplied log.

    experiments/row-pairs/reproduce.sh 13
    experiments/row-pairs/reproduce.sh 12
    python3 experiments/row-pairs/verify_witness.py

The canonical-base generator uses the Cargo manifest, lockfile and source copied from enumerate/fast
at [commit e000967](https://github.com/shmulc8/crack-the-test/tree/e000967339033899705a2ee09eceb1daa07f3471/enumerate/fast).
The checker is dependency-free Rust in [holes.rs](holes.rs), compiled with
`rustc --edition=2021 -O -C target-cpu=native`.
The SHA-256 of src/main.rs is
4c972399a5d0d04c239ceca20d53abe666405c7cb7da245c2af550f2e0304fbf.
