# Sequential entropy estimates for the binary hypercube

See Section 4.5 of the [paper](../../paper/main.pdf) and its
[LaTeX source](../../paper/main.tex). Theorem 4.6 gives the asymptotic
bound. Theorem 4.7 and Appendix H give the finite test. The proof
uses the actual columns to choose a law on input strings and the spectrum
of the row Gram matrix to set the covariance in an entropy comparison.
The queries remain fixed. Only the input law used in the proof changes.

## Reproduction

Run `python3 spectral.py` with Python 3.10+ and assertions enabled.
No third-party packages or external solvers are required. The verifier
checks the scalar estimate and the affine inequalities on entire
intervals using fractions. It reconstructs improved.csv and checks
every row. The decimal minimum printed at the end is for orientation.
The proof uses the exact comparisons.

- finite_scalar.py checks the scalar entropy estimate. The analytic
  tail arguments and all changes of measure are in the paper.
- witness.csv has no header. Each line gives n, q, 100a, 1000m.
  It excludes q landmarks at width n using covariance floor a
  and slope m. Each exclusion propagates to all larger widths by
  fixing extra coordinates.
- reference.csv is a snapshot of ../finite-bounds/bounds.csv including
  the harmonic certificate for width 909. Those earlier lower bounds
  and construction upper bounds are imported, not proved by these scripts.
- improved.csv gives the dimension, reference lower bound, best lower
  bound after adding these certificates, reference upper bound and gain.
  A zero gain means the reference lower bound is retained.

Of dimensions 20 through 1025, 129 stay unchanged, 242 gain one,
298 gain two, 283 gain three and 54 gain four. This is a comparison
with the snapshot, not a claim of priority over all other work.
The Python scripts check inequalities in the proof. They do not
formalize the probability and linear algebra arguments.
