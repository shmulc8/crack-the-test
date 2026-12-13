# Ten landmarks are optimal for the 16-, 17- and 18-cubes

The [revised paper](../../paper/main.pdf) gives a computer-assisted proof of
**β(Q₁₆) = β(Q₁₇) = β(Q₁₈) = 10**. The same exclusion gives E(9) = 15, D(8) = 14
and M(15) = M(16) = M(17) = 9. Here E and D denote the maximum widths of detecting
sign and binary matrices at a given height. M is the minimum height for
binary matrices at a given width.

The [10×18 detector](../../matrices/beta_Q18_le_10.txt) and
[9×17 binary detector](../../matrices/M17_le_9.txt) attain the upper bounds.
See [the three-column search](../q18/) and the [four edits](../q18/four-changes.html).
The 9×16 exclusion supplies all three lower bounds by column deletion.

The [interactive examples](cube-collisions.html) show a tie on all nine
rows, separation by a different ten-row detector, and the three Walsh
frames. The [TeX source](../../paper/main.tex)
and [source package](../../paper/arxiv.tar.gz) include a proof and replay instructions.
The proof uses exhaustive integer calculations. The [Lean checks](lean/)
cover several reductions and explicit certificates. The global enumeration
remains external to Lean.

## Reproduction

From this directory use Python 3.10+ and Rust 2021 with a 64-bit target.
The Python driver invokes rustc. The primary programs use only the Rust
standard library. Set RUSTC to choose a compiler.

~~~sh
python3 reproduce.py
python3 check_records.py
python3 controls.py
python3 reproduce.py --frames --scalar
python3 reproduce.py --run replay --jobs 6 --fresh
python3 reproduce.py --verify-run replay
python3 lean/check.py
~~~

* The first command enumerates the subset sums of six upper-bound
  certificates, checks the two near-misses, regenerates all three frames
  and 41 sixth-row representatives, and validates the 64 recorded parts.
  The counts and two 64-bit fingerprints per level must agree with the
  recorded totals from a separate base enumeration. These fingerprints never enter pruning.
* The next two commands test malformed records and known-positive
  15-column controls. A stale or duplicated partition must be rejected.
* The fourth command repeats the complete frame calculation, including
  the independent direct Hamming check. It visits 467,587,134 triangles.
* The fifth command starts the expensive 64-part split search. It
  performs canonical generation and both extension tests in memory. No
  intermediate files of base matrices are required. Omit --fresh for
  validated resumption from existing checkpoints.
* The sixth compares all 64 checkpoint files. Only a fresh replay repeats
  the search. The last command runs the [formal checks](lean/).

For a cluster, submit one CPU task per index on a shared filesystem.
A Slurm array indexed 0 through 63 can run

~~~sh
python3 reproduce.py --run "$output" --part "$SLURM_ARRAY_TASK_ID" --jobs 1 --fresh
~~~

Set output to an absolute path. After all tasks finish run
`python3 reproduce.py --verify-run "$output"`. Each task processes
the six-column prefixes whose zero-based indices modulo 64 equal its
index. Exactly 16,557 prefixes occur. A checkpoint must have the correct
source hash and partition number and agree with the reference results.
The original computation used a local Apple M4 Max.

## Why the search is finite

Flip columns and rows so a closest pair of sign rows is all positive
in the first row and negative only on a block B of d columns in the
second. Here d is the minimum distance up to sign. Let A denote the
other 16−d columns. Convert the remaining seven signs of each column
to bits. The two leading equations force every ternary kernel vector
to have coefficient sum zero on each block separately.

### Minimum distance at most six

A must have no nonzero balanced ternary relation. A relation on A alone
would be a relation on the whole matrix. Define Δ(A) as all its balanced
ternary sums, including zero. For each nonzero balanced coefficient vector
on B the resulting sum must avoid Δ(A). In particular, two B columns
must be distinct and their difference must avoid Δ(A). This gives a
clique problem on 128 types. After testing pairs it remains to test
the partitions of four columns into pairs and of six columns into triples.

If x is the number of ones in a row of A and s = min(x, |A|−x), the
corresponding weight on B lies in [d−s,s]. Thus a row with 2s < d
excludes the base before the clique search.

| d | Width of A | Canonical bases | After base weight test | Detecting completions |
|---:|---:|---:|---:|---:|
| 0–2 | ≥14 | 0 | 0 | 0 |
| 3 | 13 | 15,286 | 15,286 | 0 |
| 4 | 12 | 21,696,736 | 21,696,736 | 0 |
| 5 | 11 | 160,623,367 | 136,104,395 | 0 |
| 6 | 10 | 87,294,093 | 51,553,639 | 0 |

[all.rs](all.rs) canonicalizes the sorted lists under translations
of the seven-bit cube and permutations of the seven bit positions.
The first pivot is fixed. A lexicographically least list has least
prefixes. A precomputed table of 203 four-set orbits finds all maps
that could improve the first four entries, including ties. The
augmented columns (1,v) fit in eight base-16 digits modulo 2³².
A difference involving at most fourteen columns has each coefficient
of magnitude less than 16. Repeated reduction modulo 16 proves that
a packed zero is an actual zero. Open addressing tests exact equality.

[split.rs](split.rs) enumerates equally sized disjoint subsets of A.
It encodes differences in the ternary cube using balanced base three.
For the four- and six-column partitions, base eleven is sufficient since
the difference between the two sums has every coordinate in [−8,8].
Open addressing compares exact keys. A packed-byte test enforces the
row weight bounds and all pairwise distance constraints. Interchanging
the pivots complements B, so the clique search can retain just the
choices with max(B)+min(B) ≥ 127.

### A short collision in every matrix

The search establishes a stronger property. **Any nine rows leave a
collision between two keys differing in at most twelve positions.**
Thus at least 16 unordered pairs collide, without any distance restriction.

* For d from 3 to 6, A has at most thirteen columns. Every balanced
  relation in A has even support, hence at most twelve. For a relation
  using 2, 4 or 6 columns in B we allow at most 10, 8 or 6 positions in
  A respectively. No completion survives these restricted tests.
* For d at most two, take fourteen positions of A. Either the first
  thirteen already collide, or their normalized form is one of the
  15,286 bases. For each such base every one of the 128 possible extra
  columns is a difference of disjoint subset sums of sizes k and k−1,
  with k ≤ 6. Using the extra column with coefficient −1 gives the
  desired balanced relation.
* For d at least seven the stronger limit of ten follows below.

### Minimum distance at least seven

Rows of the same weight parity must be orthogonal. Some five rows
therefore form an orthogonal frame. Identify each five-sign column
with its negative and encode it by the five products obtained by
omitting one entry. These live in the 16-element group of sign vectors
of product one. Its characters are the constant, the five individual
coordinates and the ten pair products. Orthogonality kills all ten
pair coefficients of the multiplicity function. By Walsh inversion
and integrality, just three histograms remain up to symmetry. The note
gives the full argument.

[sixth_orbits.py](sixth_orbits.py) reduces the possible sixth rows
to 7, 23 and 11 representatives respectively. For each representative,
the last three rows form a triangle of pairwise compatible rows. The
combined graphs have 41,883 vertices, 8,531,804 edges and 467,587,134
triangles. These are search counts and may repeat isomorphic matrices.

* The complete mode in [frames.rs](frames.rs) checks intersections of surviving
  relation masks. It tests any remaining relations directly when the
  first 1,024 do not suffice.
* The scalar mode checks equal-distance pairs directly, using
  a different orientation for the final three rows. It shares the
  six-row representatives.
* The cost mode groups relations by support, scoring a relation
  of support s up to sign as 2^(16−s) unresolved unordered key pairs.
  It stops only after a partial sum strictly exceeds the running
  minimum. The minimum in this distance class is **544**, and the
  maximum shortest relation has support ten. The [witness](records/cost.txt)
  attains both values. The [unrestricted example](certificates/near368.txt)
  has 356 two-key groups and four three-key groups, or 368 pairs. The
  optimal unrestricted number remains unknown.

### Historical comparisons

Before consolidation, a different extension program joined signed sums
of two halves in base nine. It used ascending cliques with no pivot swap
and no final pairwise row filters. Its 64 parts found no detector. Its
counts and fingerprints for canonical bases agree with the Rust replay.
A second, anchor-based Rust generator fed a separate batch calculation
with the same support limits. Its [aggregate totals](records/totals.txt)
are checked against the single-pass Rust run. These comparisons use
the same mathematical reductions. Only the current split engine and the
comparison records are distributed. The retired programs are outside the
replay package.

## Literature and claim boundaries

[Lu and Ye, Table 2 and Theorem 3.4](https://arxiv.org/pdf/2012.00396#page=13)
already give the upper bound M(16) ≤ 9.
[Mow, Theorem 7, equation (8)](https://doi.org/10.1109/TIT.2008.2008139)
converts this into a ten-row sign matrix of width seventeen. Conversely,
an eight-row binary matrix of width fifteen would give a nine-row sign
matrix of width sixteen, now excluded. The binary width-fourteen
certificate supplies the matching lower endpoint for D(8).

[Henry Chan Jung, version 1.0.2](https://doi.org/10.5281/zenodo.24978843)
constructs ten rows at width sixteen and explicitly leaves the nine-row
case open. The result at sixteen is the lower bound. At eighteen, the new
certificate also improves on the upper bound of eleven obtained by
augmenting the best width-seventeen entry in Lu and Ye. The earlier upper bounds,
general Walsh inversion and previously published construction rules
are not priority claims. A literature check cannot establish that no
earlier proof exists.
