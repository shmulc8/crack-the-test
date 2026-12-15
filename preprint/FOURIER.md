# Why a Fourier calculation can rule out twelve landmarks

Imagine that someone has picked a 29-bit answer key. We choose twelve
fixed guesses and get the number of correct answers for each. Could those
twelve scores distinguish every possible key?

The proof counts **collisions**. A collision is a pair of keys with
the same scores on all the guesses. The method works without having to
list all possible sets of guesses.

## A two-bit example

Guess 00 once. Equivalently, record the distance from 00, which counts
the number of ones.

| Answer key | Distance |
|---|---:|
| 00 | 0 |
| 01 | 1 |
| 10 | 1 |
| 11 | 2 |

Two independent uniform keys X and Y give 16 equally likely ordered pairs.
Four are identical keys. Another two, (01,10) and (10,01), collide. The
probability of an equal distance is therefore 6/16. A perfect detector
would have just 4/16. There is one unresolved unordered pair.

## Where the cosines come from

Let z be the difference in the two distances. For any integer z, the
average of $\exp(2itz)$ as $t$ runs from 0 to $\pi$ is 1 if z is zero
and 0 otherwise. For a nonzero z the point makes a whole number of
turns around the unit circle, and the directions cancel in the average.
This is the Fourier identity we use. It turns the question “is the
difference zero?” into an average.

For a single bit the difference is −1, 0 or 1 with probabilities
1/4, 1/2 and 1/4. Averaging over the bit first gives

$$
\tfrac14 e^{-2it}+\tfrac12+\tfrac14 e^{2it}
=\tfrac12(1+\cos(2t))=\cos^2 t.
$$

Two independent bits multiply those factors. The average of $\cos^4 t$
is $3/8=6/16$, exactly the collision probability from the table.

For multiple guesses the differences are a vector. Give each guess its
own angle. Write $w_j$ for the column describing bit j across guesses,
with +1 for a guessed zero and −1 for a guessed one. Averaging the product

$$
\prod_j \cos^2(w_j\cdot t)
$$

over all the angles gives the probability that **all** distances agree.
This is the same event as all scores agreeing. For the finite proof a
carefully chosen grid gives the exact average.

## Why this proves something about every possible set of guesses

The identity alone does not rule out a detector. We need a lower bound
that holds however the guesses were chosen. The product is nonnegative,
so we can emphasize some grid points and pay an exact penalty for
changing their weights. Jensen's inequality turns the resulting product
bound into a sum of logarithms that we can control.

At 29 bits the number of positions where two guesses agree plus the
number where they differ is odd. Their difference must therefore be
nonzero. This is the inner product of the corresponding sign rows.
We choose the weights using the signs of these correlations. The
guaranteed improvement needs only their minimum absolute value, one.
It works for every matrix, even though different matrices can use
different weights. The guesses remain fixed throughout.

| Calculation on the same grid | Ratio to the perfect-detector probability |
|---|---:|
| Best single matrix-independent Jensen guarantee | At most 0.98985 |
| Perfect detector | 1 |
| Matrix-dependent lower bound, valid for every matrix | At least 1.00364 |

The first line limits a particular proof technique. It does not assert
that the true probability is below 1 times the threshold. The last line
rules out twelve guesses. See [Section 5.2 and Appendix E.2](../paper/main.pdf) for the exact
integer comparison.

## Translating the margin back into pairs

There are $2^{29}$ identical ordered pairs out of $2^{58}$ possible
ordered pairs of keys. If C distinct unordered pairs are unresolved, the
equal-score probability is $(2^{29}+2C)/2^{58}$. Its ratio to the perfect
detector threshold is $1+C/2^{28}$. Using the exact integers in
[the verifier](../experiments/finite-bounds/verify.py) gives $C\ge979183$.
Complementing both keys gives a second unresolved pair. A pair could
equal its complement only if the two keys were complementary, which
would make their distances sum to 29 and prevent a tie. So C is even.

**The grid test alone guarantees at least 979,184 unresolved pairs.** These pairs can share keys. The result gives a lower
bound of 13 landmarks. The known upper bound is 15.

## What improves when the test can change shape?

On the continuous frequency space, start by choosing a random point
on a sphere and keeping its first q coordinates. A linear map stretches
the resulting ball in some directions and shrinks it in others. Its axes
depend on correlations between the guesses. Section 5.3 and Appendix E.3 show how much
this helps even when we know only that the correlations are odd. It gives
a natural-log gap of at least 0.008925. Multiplying exp(0.008925) − 1
by 2²⁸ and rounding up proves **at least 2,406,510 unresolved pairs**
for twelve guesses on 29 bits.

At some even widths every two guesses can be orthogonal. Section 5.4
uses a degree-four polynomial on directions to favor larger contributions
to the integral. It proves β(Q₇₉₂) ≥ 170 without assuming any pair
correlation. [The exact calculation](../experiments/finite-bounds/harmonic.py)
uses rational arithmetic.

For Q₁₆, a different Fourier transform is useful. It is a finite Walsh
transform of the column counts of five orthogonal rows. It reduces the
large-distance case to just three possible frames. The remaining
exclusions require a discrete search. The [proof and replay](../experiments/q16/) cover both branches and give β(Q₁₆) = β(Q₁₇) = β(Q₁₈) = 10.
