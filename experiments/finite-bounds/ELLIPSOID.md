# Ellipsoidal Fourier tests from row correlations

The proof uses the projected sphere and its Fourier tail estimate from
[Section 5.1 and Appendix E.1 of the combined paper](../../paper/main.tex). It gives the following
lower bounds. All gap entries are rounded down in millionths of a nat.
Run `python3 experiments/finite-bounds/ellipsoid.py` from the repository root.

| Rows q | Width n | D | Radius R | ρ | Gap × 10⁶ | Lower bound on β |
|---:|---:|---:|---:|---:|---:|---:|
|12|29|57|0.883907|0.210|8925|13|
|21|61|108|0.855078|0.190|11599|22|
|62|238|399|0.852700|0.170|17637|63|
|90|374|628|0.858431|0.160|333|91|
|140|634|1065|0.863636|0.157|6583|141|

The first row strengthens the collision count at an already excluded
size. The other four exclude one more column than the previous lower
bound calculation in this repository for the corresponding row count.

## Choosing a deformation

Let W have q sign rows, n columns wⱼ and Gram matrix G = WWᵀ. For odd n,
take one block consisting of all rows and h = 1. For n ≡ 2 mod 4, group
rows by the parity of the number of minus signs and take h = 2. For every
pair i ≠ k within a block, |Gᵢₖ| ≥ h. Indeed Gᵢₖ is n minus twice the
Hamming distance, which is even within a parity class. This method makes
no such guarantee when n is divisible by four.

On each block of u ≥ 2 rows, let C have diagonal zero and off-diagonal
entries sign(Gᵢₖ). Set A on that block to αC for 0 ≤ α ≤ ρ/(u−1).
Use zero entries between blocks and on singleton blocks. Every eigenvalue
of A lies in [−ρ,ρ] by the row-sum bound, where 0 < ρ < 1.

Let T be the first q coordinates of a uniform point on the radius-R
sphere in dimension D. Use the test distribution of (I−A)^(1/2) T,
mixed over the even shifts by π/2. Its support before shifting is inside
the ball of radius R√(1+ρ) < π/(2√2), so all shifts are disjoint modulo
π. Its entropy before shifting is h(T) + ½ ln det(I−A). We use Jensen
directly on the shifted density. The deformed law need not be invariant
under coordinate sign changes.

Write yⱼ = wⱼᵀAwⱼ/q, so |yⱼ| ≤ ρ. By rotational invariance, the argument
of the j-th cosine has the distribution of R√(q(1−yⱼ)) U for a coordinate
U of a uniform point on the unit sphere in dimension D. Put

    f(y) = E ln cos²(R√(q(1−y)) U).

For independent uniform binary X,Y, the logarithm of
2ⁿ Pr[WX = WY] is at least

    (q−1+n) ln 2 − q ln π + h(T) + ½ ln det(I−A) + Σⱼ f(yⱼ).

A positive lower bound excludes detection. Suppose f(y) ≥ a + B y − c y²
on [−ρ,ρ] with B,c > 0. The baseline replaces all f by a and sets A = 0.
The next estimates lower-bound the change from that baseline.

## Paying for entropy and curvature

Define κ = Σ_{i≥2} ρ^(i−2)/i. The power series for ln(1−x), together
with tr A = 0, implies ln det(I−A) ≥ −κ tr(A²). We use an upper bound
κ' summing through i = 23 and adding ρ²²/(24(1−ρ)).

On a block, write Gᵤ for its principal submatrix, S = tr(CGᵤ) and
K = u(u−1). Then S is the sum of absolute off-diagonal entries, hence
S ≥ hK. Each diagonal of C² is u−1 and each off-diagonal entry has
absolute value at most u−2. Consequently

    tr(C²Gᵤ) ≤ nK + (u−2)S.

Also Σ yⱼ = tr(AG)/q and Σ yⱼ² ≤ tr(A²G)/q by Cauchy–Schwarz, since
each wⱼ has squared norm q. These two trace estimates handle all blocks
simultaneously, including the cross terms in each yⱼ². The contribution
of this block to the guaranteed gain is at least

    (α B S − c α² [nK + (u−2)S])/q − κ' α² K/2.

Set P = 2c(n+h(u−2)) + qκ' and α = min(ρ/(u−1), hB/P). The verifier
checks B ≥ cα(u−2), allowing S to be replaced by hK. This gives the gain
Kα(hB−αP/2)/q. For even n the program takes the minimum of the sum over
all unordered block sizes, including an empty block.

## Rational polynomial certificate

Use the cosine series in Appendix E.1 with z = 1−y. Truncating after
K₀ = 22 Fourier frequencies costs at most

    Aⱼ / [j(4qR²(1−ρ)K₀²)^j],    j = 10,

where Aⱼ = (2j)!/j! · ∏_{i=1}^j (D−2i). For frequency k, the characteristic
series has consecutive term ratio −2qR²k²z/[(l+1)(D+2l)] starting at
order l = 0. Sum through order 600. For each k, the tail is alternating
and decreasing from order 601, as checked at k = K₀ and z = 1+ρ.
Subtract the sum of the first omitted magnitudes at z = 1+ρ, including
the Fourier weights 2/k.

After combining frequencies, round each polynomial coefficient in z down
to a multiple of 2⁻¹⁰²⁴. This preserves a lower bound since z is positive.
Substitute z = 1−y by exact integer Horner steps, obtaining coefficients
pᵢ in y. Take B = p₁ and c = −p₂ + Σ_{i≥3} |pᵢ|ρ^(i−2). The constant a
is p₀ minus 2 ln 2 and both tail costs. The entropy and logarithm bounds
are the same rational enclosures as in [ball.py](ball.py).
