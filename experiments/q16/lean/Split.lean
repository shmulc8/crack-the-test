import Std

/- The row index, coefficient types and their domains are arbitrary.
For the split lemma take X and Y to be ternary coefficient vectors on
the two blocks, with the all-zero vectors as zeroX and zeroY.
The functions a and b give binary row dot products. -/
namespace Split

def dot : List Int → List Int → Int
  | u :: us, v :: vs => u * v + dot us vs
  | _, _ => 0

theorem dot_append (u v x y : List Int) (len : u.length = x.length) :
    dot (u ++ v) (x ++ y) = dot u x + dot v y := by
  induction u generalizing x with
  | nil => cases x <;> simp_all [dot]
  | cons z zs ih =>
    cases x with
    | nil => simp at len
    | cons w ws =>
      simp only [List.length_cons, Nat.succ.injEq] at len
      simp [dot, ih ws len, Int.add_assoc]

theorem sign_dot (r x : List Int) (len : r.length = x.length) :
    dot (r.map (fun b => 1 - 2*b)) x = x.sum - 2 * dot r x := by
  induction r generalizing x with
  | nil => cases x <;> simp_all [dot]
  | cons v vs ih =>
    cases x with
    | nil => simp at len
    | cons w ws =>
      simp only [List.length_cons, Nat.succ.injEq] at len
      simp only [List.map_cons, dot, List.sum_cons, ih ws len]
      rw [Int.sub_mul, Int.one_mul, Int.mul_assoc]
      omega

variable {X Y I : Type}

def DetectsSplit (zeroX : X) (zeroY : Y) (s : X → Int) (t : Y → Int)
    (a : X → I → Int) (b : Y → I → Int) : Prop :=
  ∀ x y, s x + t y = 0 → s x - t y = 0 →
    (∀ i, (s x - 2 * a x i) + (t y - 2 * b y i) = 0) →
    x = zeroX ∧ y = zeroY

theorem extension_iff (zeroX : X) (zeroY : Y) (s : X → Int) (t : Y → Int)
    (a : X → I → Int) (b : Y → I → Int)
    (t0 : t zeroY = 0) (b0 : ∀ i, b zeroY i = 0) :
    DetectsSplit zeroX zeroY s t a b ↔
      (∀ x, s x = 0 → (∀ i, a x i = 0) → x = zeroX) ∧
      (∀ y, y ≠ zeroY → t y = 0 →
        ¬ ∃ x, s x = 0 ∧ ∀ i, a x i = -b y i) := by
  constructor
  · intro det
    constructor
    · intro x sx ax
      exact (det x zeroY (by omega) (by omega)
        (fun i => by rw [sx, ax i, t0, b0 i]; decide)).1
    · intro y yn ty wit
      obtain ⟨x, sx, h⟩ := wit
      exact yn (det x y (by omega) (by omega)
        (fun i => by have hi := h i; omega)).2
  · rintro ⟨base, avoid⟩ x y plus minus rest
    have sx : s x = 0 := by omega
    have ty : t y = 0 := by omega
    have hit : ∀ i, a x i = -b y i := fun i => by have hi := rest i; omega
    have yz : y = zeroY := by
      apply Classical.byContradiction
      intro yn
      exact avoid y yn ty ⟨x, sx, hit⟩
    refine ⟨base x sx ?_, yz⟩
    intro i
    rw [hit, yz, b0 i, Int.neg_zero]

theorem weight_filter (x y m d : Int) :
    (d ≤ x + y ∧ x + y ≤ m ∧ d ≤ x + d - y ∧ x + d - y ≤ m) ↔
    (d - min x (m - x) ≤ y ∧ y ≤ min x (m - x)) := by
  omega

/- The extra coordinate contributes to the total but not to the
original binary measurements. This proves injectivity of the augmentation. -/
theorem binary_to_sign (s : X → Int) (a : X → I → Int)
    (detects : ∀ x y, (∀ i, a x i = a y i) → x = y)
    (x y : X) (u v : Int) (first : u + s x = v + s y)
    (rest : ∀ i, u + s x - 2 * a x i = v + s y - 2 * a y i) :
    x = y ∧ u = v := by
  have same : x = y := detects x y (fun i => by have hi := rest i; omega)
  rw [same] at first
  exact ⟨same, by omega⟩

#print axioms sign_dot
#print axioms dot_append
#print axioms extension_iff
#print axioms weight_filter
#print axioms binary_to_sign
end Split
