# A degree-four correction to the collision bound

This is a companion proof to [the ellipsoid test](ELLIPSOID.md). The
idea is to bias the sphere toward directions where the log collision
integrand is unusually large. A degree-four harmonic sees structure even
when every two rows are orthogonal. The case at width 792 uses no
parity-based deformation.

| q | n | D | R | ρ | L | α | t | Lower bound on β | Gap × 10⁶, rounded down |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
|89|369|620|0.858564|0.150|1.33|0.19|0.039|90|824|
|91|379|637|0.858974|0.190|1.313|0.19|0.043|92|104|
|128|570|958|0.862917|0.140|1.37|0.205|0.040|129|12697|
|159|737|1238|0.864915|0.138|1.33|0.195|0.046|160|2362|
|169|792|1331|0.865710|0|1.30|0.22|0.050|170|3225|
|190|909|1527|0.866632|0.145|1.32|0.190|0.050|191|1558|

Run **python3 experiments/finite-bounds/harmonic.py** to recompute the
bounds using integers and rational arithmetic. Each gap bounds
$\ln(2^n\Pr[WX=WY])$ from below for every sign matrix of the indicated
size. The calculation and the proof use natural logarithms.

The width-379 certificate also uses the [signed correction in Appendix E.4
of the paper](../../paper/main.tex). At this width orienting rows to even
weight forces each off-diagonal Gram entry to be −1 modulo four. Keeping
the cubic determinant term and bounding the signed third moment gives
the stronger tilt penalty specified there. The other five rows use the
estimates below directly.

## 1. An eigenvalue alternative

Use the notation of the ellipsoid test. Put $S=(I-A)^{1/2}$ and write
$Sw_j=\sqrt{qz_j}\,v_j$ with $v_j$ a unit vector in the measured
$q$-space and $z_j=1-y_j$. The deformation parameter is $\rho$ in the
table, with $A=0$ if $\rho=0$. Obtain the polynomial lower envelope
$f(y)\ge a+By-cy^2$ on the wider interval $|y|\le\rho+\alpha(1-\rho)$.
Use this same envelope for the choice of the blocks of $A$ and for
their gain. Write $J_0$ for the undeformed baseline with constant $a$,
and $J$ for this baseline plus the certified block gain.

If $SGS$ has an eigenvalue $\lambda\ge Ln$, shrink the spherical
coordinates along its unit eigenvector $e$ by $\sqrt{1-\alpha}$ before
applying $S$. This adds $\frac12\ln(1-\alpha)$ to the entropy and
increases each $y_j$ by $\delta_j=\alpha z_j(e\cdot v_j)^2$. Thus
$\sum\delta_j=\alpha\lambda/q$, $\delta_j\le\alpha(1+\rho)$ and
$y_j+\delta_j\le\rho+\alpha(1-\rho)$. The proof of the ellipsoid
bound now gives at least
\[
 J+\tfrac12\ln(1-\alpha)
 +\alpha [B-c(2\rho+\alpha(1+\rho))] Ln/q.
\]
The bracket is checked positive. This shrunk support is contained
in the original ellipsoid.

In the other case we have the operator inequalities
\[
 \sum_j z_j v_jv_j^\top\preceq (Ln/q)I,\qquad
 \sum_j v_jv_j^\top\preceq U I,\quad U=\frac{Ln}{(1-\rho)q}.
\]
Also assume the mean of the $y_j$ is at most
$Y=(1/50+\ell-J_0+cn\rho^2)/(Bn)$, where $\ell$ is the upper bound
on $-\tfrac12\ln\det(I-A)$ from the ellipsoid calculation, maximized over
the possible block sizes. Otherwise the first ellipsoid alone yields a
gap of at least $1/50$. Set $Y=0$ when $\rho=0$.

## 2. Moments of a spherical harmonic

Let $X$ here denote a uniform point on the unit sphere in $\mathbb R^D$.
Use its first $q$ coordinates $X'$ for the query angles $RSX'$.
All tensors below are zero outside the first $q$ coordinates.
For a symmetric trace-free tensor $T$ of order four let
$H(X)=T[X,X,X,X]$. Here trace-free means that contracting any two
indices gives zero. Write $d_m(D)=\prod_{a=0}^{m-1}(D+2a)$.
Then $\mathbb EH=0$ and
$\mathbb EH^2=24\|T\|^2/d_4(D)$ in the Euclidean tensor norm.
Indeed the moment of $2m$ linear forms on the unit sphere is the sum
over pairings of products of inner products divided by $d_m(D)$.
This follows by taking normal vectors, expanding their exponential
moment $\exp(\|s\|^2/2)$ and separating radius and direction.
Internal pairings within a copy of $T$ vanish.

Write $\phi_d(k,z)=\mathbb E\cos(2kR\sqrt{qz}\,X_1)$ in dimension $d$.
For $l=0,\ldots,4$ put
\[
 U_{d,l}(z)=\sum_{k\ge1}
 \frac{2(-1)^{k+1}}{k}(4qR^2 k^2 z)^l\phi_d(k,z).
\]
For a fixed column put $F_j(X)=\ln\cos^2(R\sqrt{qz_j}\,v_j\cdot X)$.
Pairing against the cosine series gives
\[
 \mathbb E[H F_j]=\frac{U_{D+8,2}(z_j)}{d_4(D)}\,T[v_j^4].
\]
Indeed the four tensor indices must all pair with the exponential
indices. Their removal contributes the fourth power of the frequency
divided by $d_4(D)$, leaving the characteristic series in dimension
$D+8$. Likewise
\[
 \frac{\mathbb E[H^2 F_j]}{\mathbb EH^2}-\mathbb EF_j
 = U_{D+8,0}(z_j)-U_{D,0}(z_j)
   +\sum_{l=1}^4 b_l(z_j)\frac{\|T[v_j^l]\|^2}{\|T\|^2},
\]
where $T[v^l]$ contracts $l$ indices against $v$ and
\[
 b_l(z)=\frac{(-1)^l\binom4l}{l!\,d_l(D+8)}
 U_{D+8+2l,l}(z).
\]
In this pairing $4-l$ indices from each copy of $T$ pair across the
copies, in $\binom4l^2(4-l)!$ ways. The other $2l$ indices pair with
the exponential, leaving dimension $D+8+2l$. Dividing by 24 gives
$\binom4l/l!$. These calculations first apply to each frequency by the
absolutely convergent exponential series. For log cosine, use Abel
regularization as in Appendix E.1 of the combined paper. The polynomial weights
are bounded on the sphere and the Fourier tails below are summable.

## 3. A direction with a large linear gain

Write $P(v)$ for the trace-free projection of $v^{\otimes4}$ in $q$
dimensions. For unit $v,w$,
\[
 \langle P(v),P(w)\rangle=K((v\cdot w)^2),\qquad
 K(s)=s^2-\frac{6s}{q+4}+\frac{3}{(q+2)(q+4)} .
\]
Indeed the homogeneous polynomial
$(v\cdot x)^4-6\|x\|^2(v\cdot x)^2/(q+4)
 +3\|x\|^4/((q+2)(q+4))$ has zero Laplacian and differs from the
fourth power by a multiple of $\|x\|^2$. These are precisely the
trace-free condition and the perpendicular correction.

The verifier bounds $a_j=-U_{D+8,2}(z_j)$ below by a positive affine
function of $y_j$ of negative slope. Its value at $Y$ is $w>0$, so
$\sum a_j\ge nw$. Take $T$ in the direction $-\sum a_jP(v_j)$ and
normalize so $\mathbb EH^2=1$. To see that this direction is nonzero,
let $x=\min(3/(q+4),(U-1)/(n-1))$, $m=2x-6/(q+4)$ and
$b=3/((q+2)(q+4))-x^2$. For off-diagonal terms use the tangent
$K(s)\ge b+ms$. Since $m\le0$ and
\[
 \sum_{i\ne j}a_i a_j(v_i\cdot v_j)^2\le (U-1)\sum a_i^2
\]
by $2a_i a_j\le a_i^2+a_j^2$ and the operator bound, the squared norm
of the sum is at least
\[
 C\sum a_i^2+b(\sum a_i)^2\ge n w^2(C+nb),
 \qquad C=K(1)-b+m(U-1).
\]
Both $C\ge0$ and $C+nb>0$ are checked. Therefore
$\mathbb E[H\sum F_j]\ge N=\sqrt{nw^2(C+nb)/(24d_4(D))}$.

For the quadratic term, let $\Delta$ be a lower bound on
$U_{D+8,0}-U_{D,0}$, and let $B_*$ be the sum over $l$ of upper bounds
on $\max(0,-b_l(z)/z)$ on $1-\rho\le z\le1+\rho$.
Contracting further against a unit vector cannot increase the norm.
The weighted operator bound thus gives
\[
 \sum_j \mathbb E[(H^2-1)F_j]\ge n\Delta-B_*Ln/q .
\]

## 4. Entropy of the changed law

Reweight the sphere by $g=(1+tH)^2/(1+t^2)$ and keep the uniform shifts.
The weight depends only on $X'$, so the same density ratio applies after
projection and the invertible linear map. Write $p$ for the original
projected and transformed density before the shifts. The contribution
from $-\ln p$ at first order vanishes by trace-freeness conditional on
$\|X'\|$. Under weight $H^2$ the squared radius changes from
$\operatorname{Beta}(q/2,(D-q)/2)$ to
$\operatorname{Beta}(q/2+4,(D-q)/2)$ by homogeneity. Differentiating
the beta integral therefore gives
\[
 \mathbb E[(H^2-1)(-\ln p)]
 =D_*=\frac{D-q-2}{2}\sum_{i=0}^3 \frac{2}{D+2i}.
\]

For the entropy penalty, $\mathbb EH^4\le639$. In the pairing expansion
for four copies of $T$, the numbers of edges between opposite pairs
of copies agree, say $a,b,c$ with $a+b+c=4$. Every contraction is at
most $\|T\|^4$ by Cauchy–Schwarz, first grouping two tensors on each
side and then bounding the norm of each partial contraction by the
product of norms. The multiplicity is $(4!)^4/(a!b!c!)^2$. Divide by
$(4!)^2$ and use $d_4(D)^2\le d_8(D)$ to get the sum of the squared
multinomial coefficients, 639. Hence $\mathbb E|H|^3\le\sqrt{639}<26$.
For real $u$, with the continuous value at $-1$,
\[
 (1+u)^2\ln(1+u)^2\le 2u+3u^2+\tfrac23|u|^3.
\]
Integrate the second derivative $6+4\ln|1+u|\le6+4|u|$ twice.
Using $(1+t^2)\ln(1+t^2)\ge t^2$ now gives
$\mathbb E[g\ln g]\le(2t^2+52t^3/3)/(1+t^2)$.
The final lower bound in this branch is
\[
 J+\frac{2tN-t^2(B_*Ln/q-n\Delta-D_*+2+52t/3)}{1+t^2}.
\]

## 5. Exact numerical enclosures

For the baseline use the rational polynomial in [ellipsoid.py](ellipsoid.py).
For each $U_{d,l}$ use $K_0=28$ frequencies and the derivative bound
$A_j(d)$ of the ellipsoid test with $j=14$. Summing absolute tails by
the integral test gives at most
\[
 \frac{A_j(d)}{(j-l)(4qR^2(1-\rho)K_0^2)^{j-l}}.
\]
In each characteristic series retain orders 0 through 850. As in the
ellipsoid test, the first omitted magnitudes at $z=1+\rho$ bound the
remainders. Round combined coefficients in $z$ down on a $2^{-1024}$
mesh and charge the full absolute rounding errors. The factor
$(4qR^2)^l$ is applied after rounding, with $z^l$ included in the
polynomial. Translate to $y=1-z$ exactly. Bound all unused powers by
their absolute coefficients times powers of $\rho$. For the affine
upper bound on $U_{D+8,2}$ check that the quadratic coefficient plus
all higher-order absolute contributions after factoring out $y^2$
is nonpositive. For $b_l(z)/z$ divide the polynomial exactly by $1-y$
and divide its error by $1-\rho$. Square roots for $N$ are rounded
down to multiples of $10^{-10}$ by integer square root.
