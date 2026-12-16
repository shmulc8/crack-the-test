# Findings

A lab notebook for the whole investigation, including the parts that failed.
Negative results and measurements are retained as context for the successful
enumeration approach.

Everything below concerns **detecting matrices**: a q×n matrix with entries ±1
such that no nonzero z ∈ {−1,0,1}ⁿ has Wz = 0. See the root README for why
β(Q_n) = min { q : a q×n detecting matrix exists }.

---

## 1. Results

| result | status | how |
|---|---|---|
| **β(Q₁₄) = 9** | proved | no 8×14 and no 7×14 detecting matrix exists (exhaustive) |
| **β(Q₁₅) = 9** | proved | no 8×15 (column deletion from 8×14); 9×15 matrix in `matrices/` |
| **β(Q₁₆) = β(Q₁₇) = β(Q₁₈) = 10** | computer-assisted proof | [split and Walsh searches](experiments/q16/), 10×18 certificate |
| At least 4, 40, 16, 128 and 768 unresolved unordered pairs for dimensions 14–18 respectively | one fewer landmark than optimal | [Section 3.5](paper/main.pdf) uses a covering argument on short relations |
| **D(8) = 14, M(15) = M(16) = M(17) = 9** | consequences | binary-to-sign augmentation and binary witnesses at widths 14 and 17 |
| **M(14) = 8** | literature-derived; independently certified here | Erdős–Rényi coin weighing; β(Q₁₄)=9 gives ≥ 8, certificate `matrices/M14_le_8.txt` gives ≤ 8 |
| **D(7) = 12** | reproved | largest dissociated set in {0,1}⁷; `E(8) = 13` gives `D(7) ≤ 12` via `E(q) ≥ D(q−1)+1`, McKay's sets give ≥ 12 |
| β(Q₂₄) ≤ 13, β(Q₂₆) ≤ 14, β(Q₂₉) ≤ 15 | certified | explicit matrices in `matrices/` |
| β(Q₁₁) = β(Q₁₂) = β(Q₁₃) = 8 | reproduced | agrees with OEIS A303735 (Miller, MaxSAT, 2023) |

β(Q₁₄) = 9 confirms the value Mladenović et al. (2012) predicted from an
approximation algorithm. OEIS A303735 now records the values through n = 15.

---

## 2. What worked: enumeration, not search

The winning method (`enumerate/`) rests on one reformulation. Normalising row 0
to all +1 by flipping column signs makes every column one of 2^(q−1) *types*, and

> W is detecting ⟺ the 2ⁿ subset sums of its columns are pairwise distinct.

This is the classical coin-weighing formulation, and it collapses the search from
2^112 sign matrices (for 8×14) to 14-subsets of a 128-element set. Adding a
column `c` to a set with subset-sum set `S` is legal iff `(S + c) ∩ S = ∅` — one
hash probe per existing sum, early exit on collision.

### Measured effect of each optimisation (7×11, single core)

| version | nodes | time |
|---|---|---|
| plain DFS, first two columns canonicalised | 256,123,828 | 107 s |
| \+ Read–Faradžev lex-min pruning to depth 6 | 847,356 | 2.40 s |
| \+ monotone candidate lists, lookahead prune, popcount precheck | **189,831** | **1.75 s** |

**1,350× fewer nodes, 61× faster.** Lex-min pruning is sound because a lex-least
set has lex-least prefixes: if a group element made some prefix smaller it would
make the whole set smaller. Verified by rerunning with symmetry breaking off —
same verdicts, 2.5× more nodes.

### What canonical pruning does to the 8×14 frontier

| depth | nodes without lex-min pruning | with it |
|---|---|---|
| 5 | 1,282,411 | 1,082 |
| 6 | 34,942,921 | 11,364 |

A ~3,000× reduction. This is what turned 8×14 from an estimated 3.5 × 10¹³ nodes
(≈ a year on a laptop) into ~340 million nodes and **9.5 minutes on 10 cores**.

### Cost estimates, for calibration

Deeper canonicalisation keeps cutting nodes but costs more per node, so there is
an optimum. On 7×11: depth 6 → 2.40 s, depth 7 → 1.75 s, depth 8 → 5.30 s,
depth 9 → 12.85 s. Pick it empirically per (q, n).

---

## 3. What did not work

The timing and iteration figures in this section are contemporaneous campaign
notes. The large raw solver logs are not distributed in this repository, so
these measurements are context—not independently reproducible proof evidence.

### CEGAR / SAT never closed the problem

A counterexample-guided loop proposes a matrix with a SAT solver, finds a kernel
vector, forbids it for all matrices, and repeats until UNSAT. In these experiments
it did not close the target instances.

- It never closed **7×11** — the smallest negative ladder instance tested —
  after **13 hours** and ~6,600 accumulated constraints. The enumerator settled
  it in 1.75 s. Candidates reliably reached one or two kernel vectors and then
  crawled.
- The published-values ladder gives a sense of the growth in constraints needed:

  | instance | constraints at UNSAT |
  |---|---|
  | 3×4 | 9 |
  | 3×5 | 25 |
  | 4×6 | 60 |
  | 5×7 | 150 |
  | 5×8 | 238 |
  | 6×9 | 961 |
  | 6×10 | 1,440 |

  The 8×14 run passed 29,000 constraints without converging.

### Encoding cardinality *disequality*: totalizers waste most of their work

Each forbidden kernel vector needs, per row, only the one-directional implication
"this row forces a nonzero dot product". A totalizer computes a full sorted
order. Measured on the real 29,000-constraint 8×14 instance:

| encoding | aux vars / constraint | clauses / constraint |
|---|---|---|
| totalizer | 218.5 | 947.5 |
| sequential counter (truncated) | 277.4 | 978.1 |
| binary adder tree | 116.7 | 646.9 |
| **direct forbid-each-exactly-half, support ≤ 8** | **54.9** | **565.1** |

The direct encoding uses **no auxiliary variables at all**, at a cost of
C(|S|,t) clauses per row; above support 8 that trade goes bad, so it falls back
to a totalizer. The support-8 cutoff beats cutoffs of 6, 10 and 12 on *both*
variables and clauses. Effect: 6×9 went from 40 s / 72,913 variables to
**4 s / 5,437 variables**, and iterations on 8×14 got ~100× cheaper.

### Transplanted constraints slowed these runs

Workers seeded with a shared pool of ~33,000 previously-discovered constraints
ran **two to three orders of magnitude slower per iteration** than workers that
started empty and learned their own (~3 iterations/hour versus ~15/minute). The
constraints were valid, but seeding them hurt performance in these runs.

### Symmetry-aware counterexample mining did not improve convergence

Mining each proposal's symmetry orbit and forbidding those kernel vectors too
raised the fresh-constraint rate ~50× (from ~10 to ~500 per iteration) but did
**not** reduce the kernel-vector count over five rounds. The surviving
near-misses were genuinely distinct matrices, not disguised duplicates. The
symmetry needed exploiting at the level of *object generation*, not constraint
learning — which is what the enumerator does.

---

## 4. Verification discipline

For the exact value, in order of how much weight we place on it:

1. **External agreement.** The enumerator reproduces β(Q₁₁), β(Q₁₂), β(Q₁₃) = 8,
   computed independently by V. S. Miller in 2023 with a MaxSAT solver. Two
   unrelated methods give the same answers. This is a useful outside control at
   smaller parameters, not an independent check of 8×14.
2. **Agreement with an independent 2014 dataset.** The 8×13 output is compared
   against Brendan McKay's extremal dissociated sets in {0,1}⁷, computed by a
   different author with different code in a different formulation. All
   **118,485** of his inequivalent sets occur among ours under a common
   canonicalisation, with none missing; each of them, adjoined with the zero
   vector, is a valid 8×13 detecting matrix (118,485 / 118,485); and every
   12-set we derive that is *not* in his file is re-tested by brute force and
   confirmed non-dissociated, accounting for the difference exactly. Details and
   code in [`enumerate/crossvalidate/`](enumerate/crossvalidate/). This covers
   8×13, not 8×14.
3. **Positive control on the machinery.** The identical code and flags — including
   the work-splitting — *do* find matrices for 8×11, 8×12 and 8×13, in every
   part. A checker that cannot fail is not a checker.
4. **Partition coherence.** All ten parts of the 8×14 run report identical node
   counts through depth 6 (`0,1,6,18,143,1082,11364`); the code assigns each
   outgoing branch to exactly one valid partition.
5. **Sampled extension check.** `enumerate/verify_extensions.py` rebuilds sums in
   Python and tries all 128 extension columns for each supplied 8×13 matrix. The
   recorded result covers 40 sampled classes. It is a positive control, not a
   second exhaustive route to the 8×14 result.
6. **Separate implementation of the decisive run.** The safe-Rust enumerator
   independently implements the parser, subset-sum table, orderly generation,
   partitioning, and search state without `unsafe` code or external crates. Its
   ten complete 8×14 runs all returned no solution and matched the C enumerator's
   full per-depth node vectors exactly. This is strong protection against an
   implementation-language bug, but it deliberately follows the same algorithm
   and pruning argument; it is not a third-party or independent-method proof.

**Known limitation.** The C enumerator and extension checker were written by the
same author in the same sitting, so items 3–5 are internal checks. The Rust run
in item 6 is separately implemented but belongs to the same project and uses the
same search argument. Items 1–2 are external, and neither covers **8×14** itself
— the one instance the new value actually depends on. A third-party exhaustive
implementation, or a SAT proof emitting a DRAT certificate, would therefore add
more confidence than another internal cross-check.

For β(Q₁₅) = 9 the upper bound is a plain certificate: `matrices/beta_Q15_le_9.txt`
is verified by `target/release/verify` and by direct enumeration of all 32,768 inputs
in `experiments/q16/reproduce.py`. The lower bound inherits whatever confidence 8×14 carries.

---

## 5. Open

- **Can ten sign rows detect nineteen columns?** We have 10 ≤ β(Q₁₉) ≤ 11.
  [Replacing three columns](experiments/q18/) solved Q₁₈. The
  [Q₁₉ searches](experiments/q19/) rule out retaining any fourteen
  columns of that solution, up to symmetry. They also exclude ten-row
  detectors containing nine rows all at mutual projective distance nine.
  [Appendix D](paper/main.pdf) further excludes any nonidentity symmetry
  of odd order under signed row permutations preserving the columns up to
  sign. The [Rust replay](experiments/q19/odd.rs) covers orders 3 and 7.
  The order-5 case follows from the five-cycle argument and the small
  capacity bound checked in that replay.

- **Is `E(q) = D(q−1) + 1`?** Only `≥` is proved. The tabulated values agree for
  q = 3…9.
- **Optimisations left on the table**, if a bigger case is attempted: replacing
  the brute-force permutation loop in the canonicity test with partition
  refinement (nauty-style) would allow canonicalising at the depths where the
  nodes actually are (11–12). Optional row-pivot symmetry is now implemented
  in Rust
  (`--pivots`). The historical decisive run left pivoting disabled. Benchmark
  pivoting and canonicalization depth on the same complete frontier before
  choosing a configuration for a larger case.

## 6. Beyond n = 29

The earlier Nikolić dynamic-programming experiment did not improve the Lu–Ye
comparison. [Pairing rows instead](experiments/paired-rows/README.md) gives
E(a+b) ≥ E(a) + E(b) + b − 1 for a ≥ b ≥ 1. The 9×15 seed alone gives 18×38
and then 36×93. This sign-only construction improves the shifted Table 4
comparison in 30 dimensions. Optimizing the sign and ternary blocks together
raises this count to 41 through Q₉₃. The full shifted table through
Q₉₄ gives 31 and 42 respectively. The [priority audit](preprint/NOVELTY.md)
maps the three recursions to Mow’s Theorems 9, 8 and 5. The 5×11 and 6×14 ternary seeds give strict gains
over augmenting a sign matrix of the same height with unit columns.
The lifts give β(Q₂₂) ≤ 12 and β(Q₂₇) ≤ 14, with binary projections
M(21) ≤ 11 and M(26) ≤ 13. The 13×24 seed also yields M(23) ≤ 12 by
a separately checked binary projection. These statements are upper bounds
on query or weighing counts. The searches have not reduced the row counts
at n = 24, 26, or 29.

## 7. Two-sided table and Q₁₆

The [finite-bounds experiment](experiments/finite-bounds/README.md) gives
219 Fourier certificates and a table through n = 1025.
The [sequential entropy calculation](experiments/column-entropy/) raises
877 of the 1,006 lower bounds for n = 20 through 1025 by one to four landmarks.
The [combined table](experiments/column-entropy/improved.csv) retains the
construction upper bounds and shows both lower bounds for each dimension.
The [combined paper](paper/main.pdf) proves a uniform asymptotic bound and
a strict separation between fixed and matrix-dependent laws on the same
grid at Q₂₉. The lower bound there is 13, and a deformed sphere guarantees
at least 2,406,510 unresolved pairs for twelve landmarks. A fourth-degree
test works even when the rows can be mutually orthogonal.

The [Q₁₆ computation](experiments/q16/) extends the earlier
[close-pair search](experiments/row-pairs/) through projective distance
six. At distance seven or eight Walsh inversion gives three possible
five-row frames, and every extension leaves at least 544 unresolved
pairs. Together these cases prove E(9) = 15. Every nine-row strategy
on 16 questions leaves a tie at distance at most 12, hence at least
16 unresolved pairs.

The two 9×16 search objectives lead to different near misses. One has only
one signed relation up to negation, while the [best pair example](experiments/q16/certificates/near368.txt) has 368 unordered pairs
of indistinguishable keys. Both fail detection.
