import Std

/-!
# Soundness of the integer packing used by the searches

The Rust programs compare vectors by packed integer keys.
For base 16 we also check the modular wraparound used by the
base enumerator and alternate ternary catalogue. The seven-digit
lemmas cover pair differences and the larger sums in split.rs.
-/

set_option maxHeartbeats 10000000

theorem base16_8_digits
    (x0 x1 x2 x3 x4 x5 x6 x7 : Int)
    (_h0 : -15 ≤ x0 ∧ x0 ≤ 15) (_h1 : -15 ≤ x1 ∧ x1 ≤ 15)
    (_h2 : -15 ≤ x2 ∧ x2 ≤ 15) (_h3 : -15 ≤ x3 ∧ x3 ≤ 15)
    (_h4 : -15 ≤ x4 ∧ x4 ≤ 15) (_h5 : -15 ≤ x5 ∧ x5 ≤ 15)
    (_h6 : -15 ≤ x6 ∧ x6 ≤ 15) (_h7 : -15 ≤ x7 ∧ x7 ≤ 15)
    (packed : x0 + 16*x1 + 256*x2 + 4096*x3 + 65536*x4 +
      1048576*x5 + 16777216*x6 + 268435456*x7 = 0) :
    x0 = 0 ∧ x1 = 0 ∧ x2 = 0 ∧ x3 = 0 ∧
      x4 = 0 ∧ x5 = 0 ∧ x6 = 0 ∧ x7 = 0 := by
  omega

theorem base3_7_digits
    (x0 x1 x2 x3 x4 x5 x6 : Int)
    (_h0 : -2 ≤ x0 ∧ x0 ≤ 2)
    (_h1 : -2 ≤ x1 ∧ x1 ≤ 2)
    (_h2 : -2 ≤ x2 ∧ x2 ≤ 2)
    (_h3 : -2 ≤ x3 ∧ x3 ≤ 2)
    (_h4 : -2 ≤ x4 ∧ x4 ≤ 2)
    (_h5 : -2 ≤ x5 ∧ x5 ≤ 2)
    (_h6 : -2 ≤ x6 ∧ x6 ≤ 2)
    (packed : 1*x0 + 3*x1 + 9*x2 + 27*x3 + 81*x4 + 243*x5 + 729*x6 = 0) :
    x0 = 0 ∧ x1 = 0 ∧ x2 = 0 ∧ x3 = 0 ∧ x4 = 0 ∧ x5 = 0 ∧ x6 = 0 := by
  omega

theorem base11_7_digits
    (x0 x1 x2 x3 x4 x5 x6 : Int)
    (_h0 : -8 ≤ x0 ∧ x0 ≤ 8)
    (_h1 : -8 ≤ x1 ∧ x1 ≤ 8)
    (_h2 : -8 ≤ x2 ∧ x2 ≤ 8)
    (_h3 : -8 ≤ x3 ∧ x3 ≤ 8)
    (_h4 : -8 ≤ x4 ∧ x4 ≤ 8)
    (_h5 : -8 ≤ x5 ∧ x5 ≤ 8)
    (_h6 : -8 ≤ x6 ∧ x6 ≤ 8)
    (packed : 1*x0 + 11*x1 + 121*x2 + 1331*x3 + 14641*x4 + 161051*x5 + 1771561*x6 = 0) :
    x0 = 0 ∧ x1 = 0 ∧ x2 = 0 ∧ x3 = 0 ∧ x4 = 0 ∧ x5 = 0 ∧ x6 = 0 := by
  omega

theorem packed_base16_uint20_zero
    (x0 x1 x2 x3 x4 : Int)
    (_h0 : -11 ≤ x0 ∧ x0 ≤ 11) (_h1 : -11 ≤ x1 ∧ x1 ≤ 11)
    (_h2 : -11 ≤ x2 ∧ x2 ≤ 11) (_h3 : -11 ≤ x3 ∧ x3 ≤ 11)
    (_h4 : -11 ≤ x4 ∧ x4 ≤ 11)
    (wrapped : (x0 + 16*x1 + 256*x2 + 4096*x3 + 65536*x4) % 1048576 = 0) :
    x0 = 0 ∧ x1 = 0 ∧ x2 = 0 ∧ x3 = 0 ∧ x4 = 0 := by
  omega

theorem modulo_two32_zero
    (n : Int) (lower : -4294967295 ≤ n) (upper : n ≤ 4294967295)
    (wrapped : n % 4294967296 = 0) : n = 0 := by
  have divisible : (4294967296 : Int) ∣ n :=
    (Int.dvd_iff_emod_eq_zero).2 wrapped
  obtain ⟨k, multiple⟩ := divisible
  omega

/- The largest possible absolute value of an eight-nibble difference is
   15*(1+16+...+16^7) = 2^32-1.  Therefore equality of its uint32
   representation to zero is enough for the preceding digit theorem. -/
theorem packed_base16_uint32_zero
    (x0 x1 x2 x3 x4 x5 x6 x7 : Int)
    (_h0 : -15 ≤ x0 ∧ x0 ≤ 15) (_h1 : -15 ≤ x1 ∧ x1 ≤ 15)
    (_h2 : -15 ≤ x2 ∧ x2 ≤ 15) (_h3 : -15 ≤ x3 ∧ x3 ≤ 15)
    (_h4 : -15 ≤ x4 ∧ x4 ≤ 15) (_h5 : -15 ≤ x5 ∧ x5 ≤ 15)
    (_h6 : -15 ≤ x6 ∧ x6 ≤ 15) (_h7 : -15 ≤ x7 ∧ x7 ≤ 15)
    (wrapped : (x0 + 16*x1 + 256*x2 + 4096*x3 + 65536*x4 +
      1048576*x5 + 16777216*x6 + 268435456*x7) % 4294967296 = 0) :
    x0 = 0 ∧ x1 = 0 ∧ x2 = 0 ∧ x3 = 0 ∧
      x4 = 0 ∧ x5 = 0 ∧ x6 = 0 ∧ x7 = 0 := by
  have lower : -4294967295 ≤
      x0 + 16*x1 + 256*x2 + 4096*x3 + 65536*x4 +
        1048576*x5 + 16777216*x6 + 268435456*x7 := by omega
  have upper :
      x0 + 16*x1 + 256*x2 + 4096*x3 + 65536*x4 +
        1048576*x5 + 16777216*x6 + 268435456*x7 ≤ 4294967295 := by omega
  have exact : x0 + 16*x1 + 256*x2 + 4096*x3 + 65536*x4 +
      1048576*x5 + 16777216*x6 + 268435456*x7 = 0 :=
    modulo_two32_zero _ lower upper wrapped
  exact base16_8_digits x0 x1 x2 x3 x4 x5 x6 x7
    _h0 _h1 _h2 _h3 _h4 _h5 _h6 _h7 exact

#print axioms base16_8_digits
#print axioms base3_7_digits
#print axioms base11_7_digits
#print axioms packed_base16_uint20_zero
#print axioms modulo_two32_zero
#print axioms packed_base16_uint32_zero
