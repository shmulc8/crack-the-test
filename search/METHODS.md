# Search methods

Build the maintained Rust programs with `cargo build --release --locked`
from the repository root. The search infers the height from the seed matrix.
Use `--rows Q` for a random start. The exact parity test is shared with
the verifier. The verifier also has a separate meet-in-the-middle count.

```sh
target/release/search count matrices/beta_Q29_le_15.txt 29
target/release/search extend 15 matrices/beta_Q15_le_9.txt 0 512
target/release/search pair 15 matrices/beta_Q15_le_9.txt
target/release/search circ 30 0 1 --g2-start 0 --g2-end 10
```

The `anneal` and `polish` modes take a width, time budget in seconds,
seed matrix path, random seed and output path. Only `anneal` accepts
`RAND` instead of a seed file. Earlier campaign scripts required private
directories, a per-height executable and a weight cap. The current interface
uses exact counts and rejects the obsolete weight-cap argument.

## How the earlier witnesses were found

Annealing produced a 15×29 sign matrix. Taking a 14×26 submatrix and
checking its ternary kernel produced the width-26 witness. The campaign
also tried deleting columns and scanning all replacements. The numerical
upper bounds at 26 and 29 already follow from the literature. See the
[comparison](../preprint/NOVELTY.md).

## Historical SAT experiment

Counterexample-guided search over the same matrix space with an incremental SAT
solver (CaDiCaL via PySAT): propose a matrix, find a kernel vector, ban it for
ALL matrices via a totalizer encoding, repeat until UNSAT (which would prove the
bound tight at that size). Symmetry breaking: first row/column fixed, double-lex
ordering. State (the ban list) persists across restarts.

**This approach did not settle β(Q₁₄); exhaustive enumeration did** (see
[`../enumerate/`](../enumerate/)). The CEGAR experiment is documented here because its failure was informative. The figures below are contemporaneous campaign notes;
the large raw logs are not included and these timings are not proof evidence:

- **It never closed even 7×11**, the smallest negative ladder instance tested, after
  13 hours and 6,600 accumulated bans — while the enumerator settled the same
  instance in 1.75 seconds. The loop reliably drove candidates down to one or two
  kernel vectors and then crawled, learning only a handful of new constraints per
  iteration while solve times grew.
- **Encoding dominated everything.** The ban constraint only needs the
  one-directional implication "this row forces a nonzero dot product", so the
  totalizer computes far more than is used. Replacing it, for supports of size
  ≤ 8, with a direct encoding that forbids each exactly-half pattern — no
  auxiliary variables, C(|S|,t) clauses per row — took the real 29,000-ban
  instance from 218 to 55 auxiliary variables per ban and made iterations about
  100× cheaper. Worth knowing before anyone encodes cardinality *disequality*
  with an off-the-shelf totalizer.
- **Transplanted constraints were dead weight.** Workers seeded with a shared
  pool of ~33,000 previously-found bans ran two to three orders of magnitude
  slower per iteration than workers that started empty and learned their own.
- **Symmetry-aware counterexample mining fixed the wrong problem.** Mining the
  symmetry orbit of each proposal raised the fresh-constraint rate ~50×, but did
  not move the kernel-vector count — the surviving near-misses were genuinely
  distinct matrices, not disguised duplicates.

The lesson we take from it: for this problem the structure is better exploited by
generating canonical objects directly than by asking a solver to rediscover the
symmetry through learned clauses.

## Provenance

The search was built and orchestrated end-to-end with Claude (Anthropic Fable 5),
including this code. Verification is independent of the AI: run the checkers.
