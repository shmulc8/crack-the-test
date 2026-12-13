import Std

/- A sorted transformed prefix is generally a sublist of the sorted
   transformed completion, since new columns may interleave. -/
namespace Canonical

inductive LexLT : List Int → List Int → Prop where
  | head {a b : Int} {xs ys : List Int} (h : a < b) :
      LexLT (a :: xs) (b :: ys)
  | tail {a : Int} {xs ys : List Int} :
      LexLT xs ys → LexLT (a :: xs) (a :: ys)

theorem first_le {x y : Int} {xs ys : List Int}
    (h : LexLT (x :: xs) (y :: ys)) : x ≤ y := by
  cases h with
  | head h => omega
  | tail => omega

/- p is the smaller transformed prefix. q ++ r is the original list.
   z is the complete sorted image. A new element inserted before the
   head of p can only decrease that head, because types are distinct. -/
theorem prefix_pruning {p q z : List Int} (sub : p.Sublist z)
    (sorted : z.Pairwise (· < ·)) (h : LexLT p q) (r : List Int) :
    LexLT z (q ++ r) := by
  induction sub generalizing q with
  | slnil => cases h
  | @cons xs ys a sub ih =>
    cases xs with
    | nil => cases h
    | cons x xs =>
      cases q with
      | nil => cases h
      | cons y ys' =>
        have ax : a < x := (List.pairwise_cons.mp sorted).1 x (sub.subset (by simp))
        have xy := first_le h
        exact LexLT.head (by omega)
  | cons_cons _ sub ih =>
    cases h with
    | head lt => exact LexLT.head lt
    | tail t => exact LexLT.tail (ih (List.pairwise_cons.mp sorted).2 t)

theorem interleaving :
    LexLT ([1, 4, 7, 20] : List Int) ([1, 9] ++ [10, 100]) := by
  apply prefix_pruning (p := [1,7]) (q := [1,9]) (r := [10,100])
  · exact .cons_cons _ (.cons _ (.cons_cons _ (List.nil_sublist _)))
  · decide
  · exact .tail (.head (by decide))

#print axioms prefix_pruning
#print axioms interleaving
end Canonical
