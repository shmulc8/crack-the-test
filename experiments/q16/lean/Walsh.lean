import Std
namespace WalshProof
set_option maxHeartbeats 6000000
set_option maxRecDepth 4000
/- x_i is the multiplicity of the product-one sign vector indexed
by the four low bits of i, with a final bit for even parity.
After a signed row permutation, the four largest coefficients are
nonnegative in decreasing order. The last coefficient can have either sign.
The variables a,b,c,d,e are the raw character sums, before division by eight. -/
theorem normalized_moments
    (x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 a b c d e : Int)
    (total : x0 + x1 + x2 + x3 + x4 + x5 + x6 + x7 + x8 + x9 + x10 + x11 + x12 + x13 + x14 + x15 = 16)
    (orth01 : x0 + x3 + x4 + x7 + x8 + x11 + x12 + x15 - (x1 + x2 + x5 + x6 + x9 + x10 + x13 + x14) = 0)
    (orth02 : x0 + x2 + x5 + x7 + x8 + x10 + x13 + x15 - (x1 + x3 + x4 + x6 + x9 + x11 + x12 + x14) = 0)
    (orth03 : x0 + x2 + x4 + x6 + x9 + x11 + x13 + x15 - (x1 + x3 + x5 + x7 + x8 + x10 + x12 + x14) = 0)
    (orth04 : x0 + x1 + x6 + x7 + x10 + x11 + x12 + x13 - (x2 + x3 + x4 + x5 + x8 + x9 + x14 + x15) = 0)
    (orth12 : x0 + x1 + x6 + x7 + x8 + x9 + x14 + x15 - (x2 + x3 + x4 + x5 + x10 + x11 + x12 + x13) = 0)
    (orth13 : x0 + x1 + x4 + x5 + x10 + x11 + x14 + x15 - (x2 + x3 + x6 + x7 + x8 + x9 + x12 + x13) = 0)
    (orth14 : x0 + x2 + x5 + x7 + x9 + x11 + x12 + x14 - (x1 + x3 + x4 + x6 + x8 + x10 + x13 + x15) = 0)
    (orth23 : x0 + x1 + x2 + x3 + x12 + x13 + x14 + x15 - (x4 + x5 + x6 + x7 + x8 + x9 + x10 + x11) = 0)
    (orth24 : x0 + x3 + x4 + x7 + x9 + x10 + x13 + x14 - (x1 + x2 + x5 + x6 + x8 + x11 + x12 + x15) = 0)
    (orth34 : x0 + x3 + x5 + x6 + x8 + x11 + x13 + x14 - (x1 + x2 + x4 + x7 + x9 + x10 + x12 + x15) = 0)
    (momenta : a = x0 + x2 + x4 + x6 + x8 + x10 + x12 + x14 - (x1 + x3 + x5 + x7 + x9 + x11 + x13 + x15))
    (momentb : b = x0 + x1 + x4 + x5 + x8 + x9 + x12 + x13 - (x2 + x3 + x6 + x7 + x10 + x11 + x14 + x15))
    (momentc : c = x0 + x1 + x2 + x3 + x8 + x9 + x10 + x11 - (x4 + x5 + x6 + x7 + x12 + x13 + x14 + x15))
    (momentd : d = x0 + x1 + x2 + x3 + x4 + x5 + x6 + x7 - (x8 + x9 + x10 + x11 + x12 + x13 + x14 + x15))
    (momente : e = x0 + x3 + x5 + x6 + x9 + x10 + x12 + x15 - (x1 + x2 + x4 + x7 + x8 + x11 + x13 + x14))
    (order : a ≥ b ∧ b ≥ c ∧ c ≥ d ∧ d ≥ e ∧ d ≥ -e)
    (nonnegative : 0 ≤ x15) :
    (a = 16 ∧ b = 0 ∧ c = 0 ∧ d = 0 ∧ e = 0) ∨
    (a = 8 ∧ b = 8 ∧ c = 0 ∧ d = 0 ∧ e = 0) ∨
    (a = 0 ∧ b = 0 ∧ c = 0 ∧ d = 0 ∧ e = 0) := by
  have diva : a = 8 * (x0 + x14 - 2) := by grind
  have divb : b = 8 * (x0 + x13 - 2) := by grind
  have divc : c = 8 * (x0 + x11 - 2) := by grind
  have divd : d = 8 * (x0 + x7 - 2) := by grind
  have dive : e = 8 * (x0 + x15 - 2) := by grind
  have inv0 : 16 * x0 = 16 + a + b + c + d + e := by grind
  have inv15 : 16 * x15 = 16 - a - b - c - d + e := by grind
  clear total orth01 orth02 orth03 orth04 orth12 orth13 orth14 orth23 orth24 orth34
  clear momenta momentb momentc momentd momente
  omega

/- Complete histogram reconstruction, including zero multiplicities. -/
theorem normalized_histogram
    (x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 a b c d e : Int)
    (total : x0 + x1 + x2 + x3 + x4 + x5 + x6 + x7 + x8 + x9 + x10 + x11 + x12 + x13 + x14 + x15 = 16)
    (orth01 : x0 + x3 + x4 + x7 + x8 + x11 + x12 + x15 - (x1 + x2 + x5 + x6 + x9 + x10 + x13 + x14) = 0)
    (orth02 : x0 + x2 + x5 + x7 + x8 + x10 + x13 + x15 - (x1 + x3 + x4 + x6 + x9 + x11 + x12 + x14) = 0)
    (orth03 : x0 + x2 + x4 + x6 + x9 + x11 + x13 + x15 - (x1 + x3 + x5 + x7 + x8 + x10 + x12 + x14) = 0)
    (orth04 : x0 + x1 + x6 + x7 + x10 + x11 + x12 + x13 - (x2 + x3 + x4 + x5 + x8 + x9 + x14 + x15) = 0)
    (orth12 : x0 + x1 + x6 + x7 + x8 + x9 + x14 + x15 - (x2 + x3 + x4 + x5 + x10 + x11 + x12 + x13) = 0)
    (orth13 : x0 + x1 + x4 + x5 + x10 + x11 + x14 + x15 - (x2 + x3 + x6 + x7 + x8 + x9 + x12 + x13) = 0)
    (orth14 : x0 + x2 + x5 + x7 + x9 + x11 + x12 + x14 - (x1 + x3 + x4 + x6 + x8 + x10 + x13 + x15) = 0)
    (orth23 : x0 + x1 + x2 + x3 + x12 + x13 + x14 + x15 - (x4 + x5 + x6 + x7 + x8 + x9 + x10 + x11) = 0)
    (orth24 : x0 + x3 + x4 + x7 + x9 + x10 + x13 + x14 - (x1 + x2 + x5 + x6 + x8 + x11 + x12 + x15) = 0)
    (orth34 : x0 + x3 + x5 + x6 + x8 + x11 + x13 + x14 - (x1 + x2 + x4 + x7 + x9 + x10 + x12 + x15) = 0)
    (momenta : a = x0 + x2 + x4 + x6 + x8 + x10 + x12 + x14 - (x1 + x3 + x5 + x7 + x9 + x11 + x13 + x15))
    (momentb : b = x0 + x1 + x4 + x5 + x8 + x9 + x12 + x13 - (x2 + x3 + x6 + x7 + x10 + x11 + x14 + x15))
    (momentc : c = x0 + x1 + x2 + x3 + x8 + x9 + x10 + x11 - (x4 + x5 + x6 + x7 + x12 + x13 + x14 + x15))
    (momentd : d = x0 + x1 + x2 + x3 + x4 + x5 + x6 + x7 - (x8 + x9 + x10 + x11 + x12 + x13 + x14 + x15))
    (momente : e = x0 + x3 + x5 + x6 + x9 + x10 + x12 + x15 - (x1 + x2 + x4 + x7 + x8 + x11 + x13 + x14))
    (order : a ≥ b ∧ b ≥ c ∧ c ≥ d ∧ d ≥ e ∧ d ≥ -e)
    (nonnegative : 0 ≤ x15) :
    (x0 = 2 ∧ x1 = 0 ∧ x2 = 2 ∧ x3 = 0 ∧ x4 = 2 ∧ x5 = 0 ∧ x6 = 2 ∧ x7 = 0 ∧ x8 = 2 ∧ x9 = 0 ∧ x10 = 2 ∧ x11 = 0 ∧ x12 = 2 ∧ x13 = 0 ∧ x14 = 2 ∧ x15 = 0) ∨
    (x0 = 2 ∧ x1 = 1 ∧ x2 = 1 ∧ x3 = 0 ∧ x4 = 2 ∧ x5 = 1 ∧ x6 = 1 ∧ x7 = 0 ∧ x8 = 2 ∧ x9 = 1 ∧ x10 = 1 ∧ x11 = 0 ∧ x12 = 2 ∧ x13 = 1 ∧ x14 = 1 ∧ x15 = 0) ∨
    (x0 = 1 ∧ x1 = 1 ∧ x2 = 1 ∧ x3 = 1 ∧ x4 = 1 ∧ x5 = 1 ∧ x6 = 1 ∧ x7 = 1 ∧ x8 = 1 ∧ x9 = 1 ∧ x10 = 1 ∧ x11 = 1 ∧ x12 = 1 ∧ x13 = 1 ∧ x14 = 1 ∧ x15 = 1) := by
  have h := normalized_moments x0 x1 x2 x3 x4 x5 x6 x7 x8 x9 x10 x11 x12 x13 x14 x15 a b c d e total
    orth01 orth02 orth03 orth04 orth12 orth13 orth14 orth23 orth24 orth34
    momenta momentb momentc momentd momente order nonnegative
  rcases h with h | h | h
  · left; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> grind
  · right; left; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> grind
  · right; right; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> grind

#print axioms normalized_moments
#print axioms normalized_histogram
end WalshProof
