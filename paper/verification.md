# Verifying the paper

Run these commands from the unpacked anc directory. Use Python 3.10 or
later, a 64-bit Rust compiler with edition 2021 support, Lean 4.34.1
and Z3. The Fourier checks require only the Python standard library.

## Sequential entropy bound

Run `python3 entropy/spectral.py` from this directory. It checks the
scalar inequalities in Appendix H and 191 affine bounds by rational
arithmetic, then reconstructs entropy/improved.csv. For comparison
with the Fourier baseline run the finite checks below. These numerical
checks rely on the probability and matrix arguments in the paper.

## Certificates and finite bounds

~~~sh
python3 check_matrices.py
rustc -O --edition=2021 verify.rs -o verify
./verify --count certificates/beta_Q18_le_10.txt
(cd finite && python3 test_fourier.py && python3 verify.py)
~~~

The first command compares the nine matrices in the paper and supplement against the input files.
The next two build the verifier and check the 18-cube example.
The last command runs the Fourier tests and verifies the numerical
bounds and ternary constructions in Sections 5 and 6.

## Extensions, symmetry and formal checks

~~~sh
python3 q18/verify.py
python3 q18/blockers.py --lean --z3
rustc --edition=2021 -O q19/odd.rs -o odd19
./odd19
~~~

These check the construction and recorded counts, the thirty support
bounds in Appendix A, and the odd-order exclusion in Appendix D.
To repeat the ternary enumeration, extension tests and search for
the minimum changes in the [supplement](supplement.md), run the longer command below.

~~~sh
python3 q18/verify.py --full --python --repair
~~~

The remaining instructions cover the two branches of the exclusion
in Section 3. Checking existing records and regenerating them are
separate operations. The full search can be distributed by appending
'--part i' to the command using '--run replay' for each i from 0 to 63.
