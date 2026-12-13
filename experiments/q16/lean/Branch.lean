import Std
namespace Branch
set_option maxHeartbeats 8000000
set_option maxRecDepth 4000
inductive T where | m | z | p
open T
def val : T → Int | m => -1 | z => 0 | p => 1
def pick {α : Type} (i : T) (x y w : α) : α :=
  match i with | m => x | z => y | p => w
structure Coeff where
  c0 : T
  c1 : T
  c2 : T
  c3 : T
  c4 : T
  c5 : T
  c6 : T
  c7 : T
  c8 : T
  c9 : T
  c10 : T
  c11 : T
  c12 : T
/- Columns of A, low bit first: 0 1 2 4 7 8 16 41 62 74 93 100 115. -/
def valid (a b c d e f g : T) (x : Coeff) : Bool :=
  (val x.c0 + val x.c1 + val x.c2 + val x.c3 + val x.c4 + val x.c5 + val x.c6 + val x.c7 + val x.c8 + val x.c9 + val x.c10 + val x.c11 + val x.c12 == 0) &&
  (val x.c1 + val x.c4 + val x.c7 + val x.c10 + val x.c12 == val a) &&
  (val x.c2 + val x.c4 + val x.c8 + val x.c9 + val x.c12 == val b) &&
  (val x.c3 + val x.c4 + val x.c8 + val x.c10 + val x.c11 == val c) &&
  (val x.c5 + val x.c7 + val x.c8 + val x.c9 + val x.c10 == val d) &&
  (val x.c6 + val x.c8 + val x.c10 + val x.c12 == val e) &&
  (val x.c7 + val x.c8 + val x.c11 + val x.c12 == val f) &&
  (val x.c9 + val x.c10 + val x.c11 + val x.c12 == val g)
def all3 (f : T → Bool) := f m && f z && f p
theorem cover {f : T → Bool} (h : all3 f = true) (i : T) : f i = true := by
  simp only [all3, Bool.and_eq_true] at h
  cases i with | m => exact h.1.1 | z => exact h.1.2 | p => exact h.2
def case_mmm (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,p,p,z,m,m,z,z,z,z,z,z,m⟩
    ⟨z,z,p,p,m,z,z,z,m,z,z,z,z⟩
    ⟨p,z,z,p,m,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,p,m,z,z,z,z,z,m,z,z⟩
    ⟨p,m,p,p,m,m,z,p,m,z,z,z,z⟩
    ⟨z,z,p,z,m,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,z,z,p,m,m,z,p,z,z,m,z,z⟩
    ⟨z,p,z,z,m,z,z,z,z,z,m,p,z⟩
    ⟨p,m,p,z,m,m,z,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,p,z,m,p,z,m,z,m,z,z,z⟩
    ⟨p,p,z,z,m,z,z,m,z,z,z,z,z⟩
    ⟨z,z,z,p,m,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,p,z,m,z,z,z,z,m,z,z,z⟩
    ⟨z,m,p,p,m,m,p,p,m,z,z,z,z⟩
    ⟨p,p,z,m,m,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,z,z,p,m,m,p,p,z,z,m,z,z⟩
    ⟨p,z,p,m,m,z,z,z,z,m,z,p,z⟩
    ⟨z,m,p,z,m,m,p,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,z,p,m,m,p,z,z,z,z,m,z⟩
    ⟨z,p,z,z,m,z,p,m,z,z,z,z,z⟩
    ⟨p,p,m,z,m,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,m,z,p,z,z,m,z,z,z⟩
    ⟨p,z,z,z,m,m,p,z,z,z,z,z,z⟩
    ⟨z,p,z,m,m,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,p,z,m,m,p,p,z,m,z,z,z⟩
    ⟨z,z,p,m,m,z,p,z,z,m,z,p,z⟩
    ⟨p,z,z,m,m,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,p,p,z,m,z,z,z,z,z,z,z,m⟩
    ⟨p,m,z,z,z,p,z,z,m,z,z,z,z⟩
    ⟨z,z,z,p,m,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,m,z,z,p,z,z,z,z,m,z,z⟩
    ⟨z,m,p,p,m,z,z,p,m,z,z,z,z⟩
    ⟨p,m,z,p,m,m,z,p,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,p,m,z,z,p,z,z,m,z,z⟩
    ⟨p,z,m,p,m,m,z,p,z,p,m,z,z⟩
    ⟨z,m,p,z,m,z,z,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,z,p,m,z,z,z,z,z,z,m,z⟩
    ⟨z,p,z,z,m,p,z,m,z,z,z,z,z⟩
    ⟨p,p,m,z,m,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,m,p,z,z,z,m,z,z,z⟩
    ⟨p,z,z,z,m,z,z,z,z,z,z,z,z⟩
    ⟨z,m,z,p,m,m,p,p,m,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,z,m,z,z,p,z,m,z,z,z⟩
    ⟨z,z,m,p,m,m,p,p,z,p,m,z,z⟩
    ⟨p,z,z,m,m,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,m,z,p,z,z,z,z,m,z⟩
    ⟨p,z,m,m,z,p,p,m,z,z,z,z,z⟩
    ⟨z,p,m,z,m,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,m,z,p,p,z,z,m,z,z,z⟩
    ⟨z,z,z,z,m,z,p,z,z,z,z,z,z⟩
    ⟨p,z,m,z,m,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,m,z,p,p,z,m,z,z,z⟩
    ⟨p,m,z,z,m,m,p,p,z,z,z,z,z⟩
    ⟨z,z,z,m,m,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,z,z,m,z,p,z,z,z,z,z,z,m⟩
    ⟨z,p,z,z,m,z,z,z,z,p,z,z,m⟩
    ⟨p,m,m,z,z,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,m,z,z,p,z,z,z,z,m⟩
    ⟨p,z,z,z,m,p,m,z,z,z,z,z,z⟩
    ⟨z,m,z,p,m,z,z,p,m,p,z,z,z⟩)
    (pick g
    ⟨p,m,m,z,z,p,z,p,z,z,m,z,z⟩
    ⟨z,z,m,p,m,z,z,p,z,p,m,z,z⟩
    ⟨p,z,z,m,m,p,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,m,p,z,z,z,z,z,m,z⟩
    ⟨p,z,m,p,m,z,z,z,z,p,z,m,z⟩
    ⟨z,p,m,z,m,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,p,m,z,z,p,z,z,z,m,z⟩
    ⟨z,z,z,z,m,p,z,z,z,z,z,z,z⟩
    ⟨p,z,m,z,m,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,m,p,z,p,z,m,z,z,z⟩
    ⟨p,m,z,z,m,z,z,p,z,z,z,z,z⟩
    ⟨z,z,z,m,m,p,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,m,z,z,p,p,z,z,z,z,m,z⟩
    ⟨z,z,m,p,m,z,p,z,z,p,z,m,z⟩
    ⟨m,p,m,z,m,p,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,p,m,z,p,p,z,z,z,m,z⟩
    ⟨m,z,z,z,m,p,p,z,z,z,z,z,z⟩
    ⟨z,z,m,z,m,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,m,p,p,p,z,m,z,z,z⟩
    ⟨z,m,z,z,m,z,p,p,z,z,z,z,z⟩
    ⟨p,m,m,z,m,m,p,p,z,p,z,z,z⟩))))
theorem case_mmm_ok : ∀ d e f g, valid m m m d e f g (case_mmm d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid m m m d e f g (case_mmm d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_mmz (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,p,p,p,m,m,z,z,z,z,z,z,m⟩
    ⟨p,m,z,p,z,z,z,z,m,z,z,z,z⟩
    ⟨z,z,z,z,z,p,z,m,m,z,z,p,z⟩)
    (pick g
    ⟨p,z,m,p,z,z,z,z,z,z,m,z,z⟩
    ⟨z,p,p,z,m,m,z,z,z,z,z,p,m⟩
    ⟨p,m,z,z,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,z,z,z,z,p,z,z,z,m,m,p,z⟩
    ⟨p,z,m,z,z,z,z,z,z,z,m,p,z⟩
    ⟨z,m,p,p,m,m,z,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,z,z,z,p,z,m,z,m,z,z,z⟩
    ⟨z,p,z,p,m,z,z,m,z,z,z,z,z⟩
    ⟨p,p,m,p,m,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,p,m,z,z,z,z,m,z,z,z⟩
    ⟨p,z,z,p,m,m,z,z,z,z,z,z,z⟩
    ⟨z,p,z,z,m,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,p,p,m,m,z,p,z,m,z,z,z⟩
    ⟨z,z,p,z,m,z,z,z,z,m,z,p,z⟩
    ⟨p,z,z,z,m,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,z,z,p,p,m,z,m,z,z,z⟩
    ⟨p,z,m,z,z,z,p,m,z,z,z,z,z⟩
    ⟨z,p,m,p,m,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,z,p,z,z,m,z,z,z⟩
    ⟨z,z,z,p,m,m,p,z,z,z,z,z,z⟩
    ⟨p,z,m,m,z,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,p,p,m,m,p,p,z,m,z,z,z⟩
    ⟨p,m,z,m,z,z,p,z,z,m,z,p,z⟩
    ⟨z,z,z,z,m,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,z,z,z,z,z,z,z,z,z,z,z,m⟩
    ⟨z,m,z,p,z,p,z,z,m,z,z,z,z⟩
    ⟨p,m,m,p,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,m,p,z,p,z,z,z,z,m,z,z⟩
    ⟨p,z,z,p,m,z,m,z,z,z,z,z,z⟩
    ⟨z,m,z,z,z,p,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,m,m,p,z,z,z,p,z,z,m,z,z⟩
    ⟨z,z,m,z,z,p,z,z,z,z,m,p,z⟩
    ⟨p,z,z,z,m,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,z,z,z,p,z,z,z,z,z,m⟩
    ⟨p,z,m,z,z,p,z,m,z,z,z,z,z⟩
    ⟨z,p,m,p,m,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,p,z,z,z,m,z,z,z⟩
    ⟨z,z,z,p,m,z,z,z,z,z,z,z,z⟩
    ⟨p,z,m,p,m,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,p,m,z,z,p,z,m,z,z,z⟩
    ⟨p,m,z,p,m,m,z,p,z,z,z,z,z⟩
    ⟨z,z,z,z,m,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,m,p,z,z,p,z,z,z,z,m,z⟩
    ⟨z,z,m,z,z,p,p,m,z,z,z,z,z⟩
    ⟨m,p,m,p,m,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,z,p,p,z,z,m,z,z,z⟩
    ⟨p,m,m,z,z,z,p,z,z,z,z,z,z⟩
    ⟨z,z,m,p,m,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,m,z,p,p,z,m,z,z,z⟩
    ⟨z,m,z,p,m,m,p,p,z,z,z,z,z⟩
    ⟨m,z,z,z,m,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,z,z,p,z,z,z,z,z,z,m⟩
    ⟨p,z,m,z,z,z,z,z,z,p,z,z,m⟩
    ⟨z,m,m,p,z,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,z,z,p,z,z,z,z,m⟩
    ⟨z,z,z,p,m,p,m,z,z,z,z,z,z⟩
    ⟨p,z,m,p,m,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,m,p,z,p,z,p,z,z,m,z,z⟩
    ⟨p,m,z,p,m,z,m,p,z,z,z,z,z⟩
    ⟨z,z,z,z,m,p,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,m,p,z,p,z,z,z,z,z,m,z⟩
    ⟨z,z,m,z,z,z,p,z,z,p,z,z,m⟩
    ⟨m,p,m,p,m,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,z,z,p,p,z,z,z,z,m⟩
    ⟨p,m,m,z,z,p,z,z,z,z,z,z,z⟩
    ⟨z,z,m,p,m,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,m,p,z,p,z,m,z,z,z⟩
    ⟨z,m,z,p,m,z,z,p,z,z,z,z,z⟩
    ⟨p,m,m,p,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,m,p,z,p,p,z,z,z,z,m,z⟩
    ⟨p,m,z,p,m,z,z,z,z,z,p,m,z⟩
    ⟨z,z,z,z,m,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨p,z,m,p,m,z,z,z,p,z,z,m,z⟩
    ⟨z,m,m,z,z,p,p,z,z,z,z,z,z⟩
    ⟨m,z,m,p,m,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,m,p,z,z,p,m,z,z,z⟩
    ⟨m,m,z,p,m,z,p,p,z,z,z,z,z⟩
    ⟨z,m,m,p,m,m,p,p,z,p,z,z,z⟩))))
theorem case_mmz_ok : ∀ d e f g, valid m m z d e f g (case_mmz d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid m m z d e f g (case_mmz d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_mmp (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,z,z,p,z,m,z,z,z,z,z,z,m⟩
    ⟨z,p,z,z,z,z,z,m,z,z,z,p,m⟩
    ⟨m,z,z,p,z,p,z,m,m,z,z,p,z⟩)
    (pick g
    ⟨z,z,p,z,z,z,z,z,z,m,z,p,m⟩
    ⟨p,z,z,z,z,m,z,z,z,z,z,p,m⟩
    ⟨z,m,z,p,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨m,z,z,p,z,p,z,z,z,m,m,p,z⟩
    ⟨z,z,m,p,z,z,z,z,z,z,m,p,z⟩
    ⟨p,z,z,p,m,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,z,p,z,m,z,m,z,z,z⟩
    ⟨p,z,m,p,z,z,z,m,z,z,z,z,z⟩
    ⟨z,m,m,z,p,p,p,m,m,z,z,p,z⟩)
    (pick g
    ⟨p,m,z,p,z,z,z,z,z,m,z,z,z⟩
    ⟨z,z,z,z,z,p,z,m,z,m,z,p,z⟩
    ⟨p,z,m,z,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,m,z,p,p,p,z,z,m,m,p,z⟩
    ⟨p,m,z,z,z,z,z,z,z,m,z,p,z⟩
    ⟨z,z,z,p,m,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,p,z,p,p,m,z,m,z,z,z⟩
    ⟨z,z,m,p,z,z,p,m,z,z,z,z,z⟩
    ⟨p,z,z,p,m,m,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,z,p,z,z,p,z,z,m,z,z,z⟩
    ⟨p,m,m,p,z,m,p,z,z,z,z,z,z⟩
    ⟨z,z,m,z,z,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,z,z,p,m,m,z,z,p,m,z,z,z⟩
    ⟨z,m,z,z,z,z,p,z,z,m,z,p,z⟩
    ⟨p,m,m,z,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,p,z,z,z,z,z,z,z,z,m⟩
    ⟨p,z,m,p,z,p,m,m,z,z,z,z,z⟩
    ⟨z,p,m,z,z,z,z,m,z,p,z,p,m⟩)
    (pick g
    ⟨p,m,z,p,z,p,m,z,z,m,z,z,z⟩
    ⟨z,z,z,z,z,z,z,z,z,z,z,p,m⟩
    ⟨p,z,m,z,z,p,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,p,z,z,z,z,p,z,m,z,p,m⟩
    ⟨p,m,z,z,z,p,m,z,z,m,z,p,z⟩
    ⟨z,z,z,p,m,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,p,z,z,p,z,z,z,z,z,m⟩
    ⟨z,z,m,p,z,p,z,m,z,z,z,z,z⟩
    ⟨p,z,z,p,m,z,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,z,p,z,p,z,z,z,m,z,z,z⟩
    ⟨p,m,m,p,z,z,z,z,z,z,z,z,z⟩
    ⟨z,z,m,z,z,p,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,z,z,p,m,z,m,z,p,m,z,z,z⟩
    ⟨z,m,z,z,z,p,z,z,z,m,z,p,z⟩
    ⟨p,m,m,z,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,m,z,z,z,p,m,p,z,z,z,m⟩
    ⟨m,z,m,p,z,p,p,m,z,z,z,z,z⟩
    ⟨z,z,z,p,m,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,p,z,p,p,z,z,m,z,z,z⟩
    ⟨z,m,m,p,z,z,p,z,z,z,z,z,z⟩
    ⟨p,m,z,p,m,m,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,p,m,z,z,z,p,m,z,z,z⟩
    ⟨p,z,m,p,m,m,z,z,p,z,z,z,z⟩
    ⟨z,m,m,z,z,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,z,z,p,z,p,z,z,z,z,z,z,m⟩
    ⟨z,z,m,p,z,z,z,z,z,p,z,z,m⟩
    ⟨p,z,z,p,m,m,m,z,z,p,p,z,m⟩)
    (pick g
    ⟨z,m,z,p,z,z,z,p,z,z,z,z,m⟩
    ⟨p,m,m,p,z,p,m,z,z,z,z,z,z⟩
    ⟨z,z,m,z,z,z,z,z,z,p,z,p,m⟩)
    (pick g
    ⟨p,z,z,p,m,m,m,p,p,z,z,z,m⟩
    ⟨z,m,z,z,z,z,z,p,z,z,z,p,m⟩
    ⟨p,m,m,z,z,p,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,m,z,p,p,p,z,z,z,z,z,m⟩
    ⟨m,z,m,p,z,z,p,z,z,p,z,z,m⟩
    ⟨z,z,z,p,m,p,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,p,z,z,p,p,z,z,z,z,m⟩
    ⟨z,m,m,p,z,p,z,z,z,z,z,z,z⟩
    ⟨p,m,z,p,m,z,m,z,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,p,m,p,m,z,p,m,z,z,z⟩
    ⟨p,z,m,p,m,z,m,z,p,z,z,z,z⟩
    ⟨z,m,m,z,z,p,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,p,m,z,z,p,p,m,p,z,z,z,m⟩
    ⟨z,m,z,z,z,z,p,z,z,z,p,z,m⟩
    ⟨p,m,m,z,z,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,z,z,z,p,z,p,z,z,z,m⟩
    ⟨m,m,m,p,z,p,p,z,z,z,z,z,z⟩
    ⟨z,m,z,p,m,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨p,m,m,z,z,p,z,z,p,m,z,z,z⟩
    ⟨z,z,m,p,m,z,z,z,p,z,z,z,z⟩
    ⟨m,m,m,z,z,p,p,z,z,z,z,p,z⟩))))
theorem case_mmp_ok : ∀ d e f g, valid m m p d e f g (case_mmp d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid m m p d e f g (case_mmp d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_mzm (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,p,z,z,z,p,z,m,z,z,m,z,z⟩
    ⟨p,m,p,z,z,z,z,z,m,z,z,z,z⟩
    ⟨z,z,p,p,m,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,z,z,z,z,z,z,z,z,m,z,z⟩
    ⟨z,p,z,p,m,m,z,z,z,p,m,z,z⟩
    ⟨p,m,p,m,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,z,p,p,m,m,z,p,z,z,m,z,z⟩
    ⟨p,z,z,m,z,z,z,z,z,z,m,p,z⟩
    ⟨z,p,z,z,m,m,z,z,z,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,p,p,m,m,z,z,z,z,z,m,z⟩
    ⟨z,p,p,z,m,z,z,m,z,z,z,z,z⟩
    ⟨p,p,z,z,m,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,p,z,z,z,m,z,z⟩
    ⟨p,z,p,z,m,m,z,z,z,z,z,z,z⟩
    ⟨z,p,p,m,m,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,z,z,z,m,p,p,z,z,m,z,z⟩
    ⟨z,z,z,m,z,z,p,z,z,z,m,p,z⟩
    ⟨p,z,p,m,m,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,p,p,m,m,p,z,z,z,z,m,z⟩
    ⟨p,z,z,m,z,z,p,m,z,z,z,z,z⟩
    ⟨z,p,z,z,m,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,m,z,z,p,z,z,m,z,z,z⟩
    ⟨z,z,p,z,m,m,p,z,z,z,z,z,z⟩
    ⟨m,p,p,m,m,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,p,z,z,m,m,p,z,p,z,m,z,z⟩
    ⟨p,m,p,z,m,z,z,z,z,m,z,z,p⟩
    ⟨z,z,p,m,m,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,z,p,m,z,z,z,z,z,z,z,z,m⟩
    ⟨z,m,p,z,z,p,z,z,m,z,z,z,z⟩
    ⟨p,m,z,z,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,p,z,z,z,z,m,z,z⟩
    ⟨p,z,p,z,m,z,m,z,z,z,z,z,z⟩
    ⟨z,m,p,p,m,m,z,p,m,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,z,z,p,z,z,m,z,z⟩
    ⟨z,z,z,p,m,m,z,p,z,p,m,z,z⟩
    ⟨p,z,p,m,m,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,p,p,m,z,z,z,z,z,z,m,z⟩
    ⟨p,z,z,m,z,p,z,m,z,z,z,z,z⟩
    ⟨z,p,z,z,m,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,m,z,p,z,z,z,m,z,z,z⟩
    ⟨z,z,p,z,m,z,z,z,z,z,z,z,z⟩
    ⟨p,z,z,z,m,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,z,z,p,p,z,z,m,z,z⟩
    ⟨p,m,p,z,m,m,z,p,z,z,z,z,z⟩
    ⟨z,z,p,m,m,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,z,z,z,z,p,z,z,z,z,m,z⟩
    ⟨z,z,z,m,z,p,p,m,z,z,z,z,z⟩
    ⟨p,z,m,m,z,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,m,z,p,p,z,z,m,z,z,z⟩
    ⟨p,m,z,m,z,z,p,z,z,z,z,z,z⟩
    ⟨z,z,z,z,m,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,z,p,m,m,z,z,z,p,m,z,z,z⟩
    ⟨z,m,p,z,m,m,p,p,z,z,z,z,z⟩
    ⟨m,z,p,m,m,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,p,m,z,p,z,z,z,z,z,z,m⟩
    ⟨p,z,z,m,z,z,z,z,z,p,z,z,m⟩
    ⟨z,m,z,z,z,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,m,z,z,z,p,z,z,z,z,m⟩
    ⟨z,z,p,z,m,p,m,z,z,z,z,z,z⟩
    ⟨p,z,z,z,m,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,z,p,z,p,z,z,m,z,z⟩
    ⟨p,m,p,z,m,z,m,p,z,z,z,z,z⟩
    ⟨z,z,p,m,m,p,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,z,z,z,p,z,z,z,z,z,m,z⟩
    ⟨z,z,z,p,m,z,z,z,z,p,z,m,z⟩
    ⟨p,z,m,m,z,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,p,m,z,z,p,z,z,z,m,z⟩
    ⟨p,m,z,m,z,p,z,z,z,z,z,z,z⟩
    ⟨z,z,z,z,m,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,z,z,p,p,p,z,z,m,z,z⟩
    ⟨z,m,p,z,m,z,z,p,z,z,z,z,z⟩
    ⟨p,m,z,z,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,z,z,p,p,z,z,z,z,m,z⟩
    ⟨p,m,m,z,z,z,p,z,z,p,z,m,z⟩
    ⟨z,z,m,m,z,p,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,m,z,p,p,z,z,z,m,z⟩
    ⟨z,m,z,m,z,p,p,z,z,z,z,z,z⟩
    ⟨m,z,z,z,m,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,m,p,z,z,p,m,z,z,z⟩
    ⟨m,m,p,z,m,z,p,p,z,z,z,z,z⟩
    ⟨z,m,z,z,m,m,p,p,z,p,z,z,z⟩))))
theorem case_mzm_ok : ∀ d e f g, valid m z m d e f g (case_mzm d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid m z m d e f g (case_mzm d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_mzz (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,z,p,z,z,m,z,z,z,z,z,z,m⟩
    ⟨z,m,p,p,z,z,z,z,m,z,z,z,z⟩
    ⟨p,m,z,p,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,p,z,z,z,z,z,z,m,z,z⟩
    ⟨p,z,p,p,m,m,m,z,z,z,z,z,z⟩
    ⟨z,m,p,z,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,m,z,p,z,m,z,p,z,z,m,z,z⟩
    ⟨z,z,z,z,z,z,z,z,z,z,m,p,z⟩
    ⟨p,z,p,z,m,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,p,z,z,p,z,m,z,m,z,z,z⟩
    ⟨p,z,z,z,z,z,z,m,z,z,z,z,z⟩
    ⟨z,p,z,p,m,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,z,z,z,z,z,z,m,z,z,z⟩
    ⟨z,z,p,p,m,m,z,z,z,z,z,z,z⟩
    ⟨p,z,z,m,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,z,p,z,m,p,p,z,z,m,z,z⟩
    ⟨p,m,p,m,z,z,z,z,z,m,z,p,z⟩
    ⟨z,z,p,z,m,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,z,p,z,m,p,z,z,z,z,m,z⟩
    ⟨z,z,z,z,z,z,p,m,z,z,z,z,z⟩
    ⟨p,z,m,z,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,z,p,z,z,m,z,z,z⟩
    ⟨p,m,z,z,z,m,p,z,z,z,z,z,z⟩
    ⟨z,z,z,m,z,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,z,p,z,m,m,z,z,p,m,z,z,z⟩
    ⟨z,m,p,m,z,z,p,z,z,m,z,p,z⟩
    ⟨p,m,z,m,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,p,z,z,z,z,z,z,z,z,z,m⟩
    ⟨p,z,z,z,z,p,m,m,z,z,z,z,z⟩
    ⟨z,m,z,p,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,z,z,p,m,z,z,m,z,z,z⟩
    ⟨z,z,p,p,m,z,m,z,z,z,z,z,z⟩
    ⟨p,z,z,p,m,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,p,z,z,z,p,z,z,m,z,z⟩
    ⟨p,m,p,p,m,m,m,p,z,z,z,z,z⟩
    ⟨z,z,p,z,m,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,z,p,z,z,z,z,z,z,z,m,z⟩
    ⟨z,z,z,z,z,p,z,m,z,z,z,z,z⟩
    ⟨p,z,m,z,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,p,z,z,z,m,z,z,z⟩
    ⟨p,m,z,z,z,z,z,z,z,z,z,z,z⟩
    ⟨z,z,z,p,m,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,p,z,z,p,p,z,z,m,z,z⟩
    ⟨z,m,p,p,m,m,z,p,z,z,z,z,z⟩
    ⟨p,m,z,m,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,p,z,z,p,z,z,z,z,m,z⟩
    ⟨m,z,z,z,z,p,p,m,z,z,z,z,z⟩
    ⟨z,z,m,z,z,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,z,p,p,z,z,m,z,z,z⟩
    ⟨z,m,z,z,z,z,p,z,z,z,z,z,z⟩
    ⟨p,m,m,z,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,m,z,z,z,p,m,z,z,z⟩
    ⟨m,m,p,p,m,m,p,p,z,z,z,z,z⟩
    ⟨z,m,z,m,z,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,z,p,z,z,p,z,z,z,z,z,z,m⟩
    ⟨z,z,z,z,z,z,z,z,z,p,z,z,m⟩
    ⟨p,z,m,z,z,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,z,z,p,z,z,z,z,m⟩
    ⟨p,m,z,z,z,p,m,z,z,z,z,z,z⟩
    ⟨z,z,z,p,m,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,p,z,p,z,p,z,z,m,z,z⟩
    ⟨z,m,p,p,m,z,m,p,z,z,z,z,z⟩
    ⟨p,m,z,p,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,p,z,p,z,z,z,z,z,m,z⟩
    ⟨p,m,m,p,z,z,z,z,z,p,z,m,z⟩
    ⟨z,z,m,z,z,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,z,z,p,p,z,z,z,z,m⟩
    ⟨z,m,z,z,z,p,z,z,z,z,z,z,z⟩
    ⟨p,m,m,z,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,m,z,z,p,z,z,p,z,m,z,z⟩
    ⟨m,m,p,p,m,z,z,p,z,z,z,z,z⟩
    ⟨z,m,z,p,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,m,z,p,z,p,p,z,z,z,z,m,z⟩
    ⟨z,m,m,p,z,z,p,z,z,p,z,m,z⟩
    ⟨m,z,m,z,z,p,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,p,m,z,z,z,p,z,z,m,z⟩
    ⟨m,m,z,z,z,p,p,z,z,z,z,z,z⟩
    ⟨z,m,m,z,z,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,m,z,p,z,z,p,m,z,z,z⟩
    ⟨z,z,z,z,m,z,z,z,p,z,z,z,z⟩
    ⟨m,m,z,p,m,m,p,p,z,p,z,z,z⟩))))
theorem case_mzz_ok : ∀ d e f g, valid m z z d e f g (case_mzz d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid m z z d e f g (case_mzz d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_mzp (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,z,p,p,z,m,z,z,z,z,z,z,m⟩
    ⟨p,z,z,p,z,z,m,m,z,z,z,z,z⟩
    ⟨z,m,z,z,p,p,z,m,m,z,z,p,z⟩)
    (pick g
    ⟨p,m,p,p,z,z,m,z,z,m,z,z,z⟩
    ⟨z,z,p,z,z,m,z,z,z,z,z,p,m⟩
    ⟨p,z,z,z,z,z,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,z,z,p,p,z,z,z,m,m,p,z⟩
    ⟨p,m,p,z,z,z,m,z,z,m,z,p,z⟩
    ⟨z,z,p,p,m,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,p,p,z,p,z,m,z,m,z,z,z⟩
    ⟨z,z,z,p,z,z,z,m,z,z,z,z,z⟩
    ⟨p,z,m,p,z,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,p,z,z,z,z,z,m,z,z,z⟩
    ⟨p,m,z,p,z,m,z,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,z,m,p,z,m,z,z,p,z,m,z,z⟩
    ⟨z,m,p,z,z,z,z,z,z,m,z,p,z⟩
    ⟨p,m,z,z,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,z,p,p,p,m,z,m,z,z,z⟩
    ⟨m,z,z,p,z,z,p,m,z,z,z,z,z⟩
    ⟨z,z,m,p,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,z,z,p,z,z,m,z,z,z⟩
    ⟨z,m,z,p,z,m,p,z,z,z,z,z,z⟩
    ⟨m,z,z,z,z,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,z,p,p,m,m,z,z,p,m,z,z,z⟩
    ⟨m,m,p,z,z,z,p,z,z,m,z,p,z⟩
    ⟨z,m,z,z,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,z,p,p,z,z,z,z,z,z,z,z,m⟩
    ⟨z,z,z,p,z,p,m,m,z,z,z,z,z⟩
    ⟨p,z,m,p,z,z,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,p,z,p,m,z,z,m,z,z,z⟩
    ⟨p,m,z,p,z,z,m,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,p,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,z,m,p,z,z,m,z,p,z,m,z,z⟩
    ⟨z,m,p,z,z,p,m,z,z,m,z,p,z⟩
    ⟨p,m,z,z,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,z,p,z,p,z,z,z,z,z,m⟩
    ⟨m,z,z,p,z,p,z,m,z,z,z,z,z⟩
    ⟨z,z,m,p,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,z,p,z,z,z,m,z,z,z⟩
    ⟨z,m,z,p,z,z,z,z,z,z,z,z,z⟩
    ⟨p,m,m,p,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,m,p,z,z,z,z,p,z,m,z,z⟩
    ⟨p,z,z,p,m,m,m,z,p,z,z,z,z⟩
    ⟨z,m,z,z,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,m,p,z,z,z,m,p,z,z,m,z⟩
    ⟨z,m,m,z,p,p,p,m,z,z,z,z,z⟩
    ⟨m,z,m,p,z,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,p,z,m,p,m,z,z,z⟩
    ⟨m,m,z,p,z,z,p,z,z,z,z,z,z⟩
    ⟨z,m,m,p,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,z,z,z,p,m,z,z,z⟩
    ⟨z,z,z,p,m,m,z,z,p,z,z,z,z⟩
    ⟨m,m,z,z,z,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,m,z,z,p,p,z,z,z,z,z,z,m⟩
    ⟨m,z,z,p,z,z,z,z,z,p,z,z,m⟩
    ⟨z,z,m,p,z,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,z,z,z,p,z,z,z,z,m⟩
    ⟨z,m,z,p,z,p,m,z,z,z,z,z,z⟩
    ⟨p,m,m,p,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,m,p,z,p,m,z,p,z,m,z,z⟩
    ⟨m,m,p,z,z,z,z,p,z,z,z,p,m⟩
    ⟨z,m,z,z,z,p,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,m,z,z,p,p,p,z,z,z,z,z,m⟩
    ⟨z,m,m,z,p,z,p,z,z,p,z,z,m⟩
    ⟨m,z,m,p,z,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,z,z,p,z,z,z,m⟩
    ⟨m,m,z,p,z,p,z,z,z,z,z,z,z⟩
    ⟨z,m,m,p,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,p,m,z,p,m,z,z,z⟩
    ⟨z,z,z,p,m,z,m,z,p,z,z,z,z⟩
    ⟨p,z,m,p,m,m,m,z,p,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,p,z,p,z,m,p,z,z,m,z⟩
    ⟨m,p,m,z,z,z,p,m,p,p,z,z,m⟩
    ⟨z,m,z,z,z,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨p,m,m,p,z,z,z,z,p,z,z,m,z⟩
    ⟨z,z,m,z,z,p,z,m,p,z,z,z,z⟩
    ⟨m,m,m,p,z,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,z,p,z,z,p,m,z,z,z⟩
    ⟨p,m,m,z,z,z,z,z,p,z,z,z,z⟩
    ⟨z,z,m,p,m,m,z,z,p,p,z,z,z⟩))))
theorem case_mzp_ok : ∀ d e f g, valid m z p d e f g (case_mzp d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid m z p d e f g (case_mzp d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_mpm (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨m,p,p,z,z,p,z,m,z,z,m,z,z⟩
    ⟨z,p,z,z,z,z,z,m,z,p,m,z,z⟩
    ⟨p,m,p,z,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,z,z,z,z,z,m,z,z⟩
    ⟨p,z,z,z,z,m,z,z,z,p,m,z,z⟩
    ⟨z,p,z,m,z,z,z,m,z,p,m,p,z⟩)
    (pick g
    ⟨p,m,p,z,z,m,z,p,z,z,m,z,z⟩
    ⟨z,z,p,m,z,z,z,z,z,z,m,p,z⟩
    ⟨p,z,z,m,z,m,z,z,z,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,m,p,p,p,m,z,z,m,z,z⟩
    ⟨p,z,p,m,z,z,z,m,z,z,z,z,z⟩
    ⟨z,p,p,z,m,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,z,p,z,z,z,m,z,z⟩
    ⟨z,z,z,z,z,m,p,z,z,p,m,z,z⟩
    ⟨m,p,z,m,z,z,p,m,z,p,m,p,z⟩)
    (pick g
    ⟨z,m,p,z,z,m,p,p,z,z,m,z,z⟩
    ⟨m,z,p,m,z,z,p,z,z,z,m,p,z⟩
    ⟨z,z,z,m,z,m,p,z,z,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,p,z,z,m,p,z,z,z,z,m,z⟩
    ⟨z,z,p,m,z,z,p,m,z,z,z,z,z⟩
    ⟨p,z,z,m,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,m,z,z,p,m,p,z,m,z,z⟩
    ⟨p,m,p,m,z,m,p,z,z,z,z,z,z⟩
    ⟨z,z,p,z,m,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨p,z,z,m,z,m,p,z,p,z,m,z,z⟩
    ⟨z,m,z,z,z,z,p,z,z,z,m,z,p⟩
    ⟨p,m,p,z,m,m,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,p,z,z,z,z,z,p,m,m,z⟩
    ⟨p,z,p,m,z,p,m,m,z,z,z,z,z⟩
    ⟨z,m,p,z,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,p,z,z,z,z,m,z,z⟩
    ⟨z,z,z,z,z,z,z,z,z,p,m,z,z⟩
    ⟨p,z,p,z,m,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,z,z,p,z,z,m,z,z⟩
    ⟨p,m,z,z,z,m,z,p,z,p,m,z,z⟩
    ⟨z,z,z,m,z,z,z,z,z,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,p,z,z,z,z,z,z,z,z,m,z⟩
    ⟨z,z,p,m,z,p,z,m,z,z,z,z,z⟩
    ⟨p,z,z,m,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,m,p,p,p,z,z,z,m,z,z⟩
    ⟨p,m,p,m,z,z,z,z,z,z,z,z,z⟩
    ⟨z,z,p,z,m,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,z,z,p,p,z,z,m,z,z⟩
    ⟨z,m,z,z,z,m,p,p,z,p,m,z,z⟩
    ⟨m,z,z,m,z,z,p,z,z,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,p,z,z,z,p,z,z,z,z,m,z⟩
    ⟨m,z,p,m,z,p,p,m,z,z,z,z,z⟩
    ⟨z,z,z,m,z,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,z,p,z,m,m,z,z,p,z,z,m,z⟩
    ⟨z,m,p,m,z,z,p,z,z,z,z,z,z⟩
    ⟨p,m,z,m,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,z,z,p,z,p,z,m,z,z⟩
    ⟨p,z,p,m,m,m,z,z,p,z,z,z,z⟩
    ⟨z,m,p,z,m,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,m,p,z,z,p,m,z,z,z,z,m,z⟩
    ⟨z,z,p,m,z,z,z,z,z,p,z,z,m⟩
    ⟨p,z,z,m,z,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,p,z,z,z,p,z,p,m,m,z⟩
    ⟨p,m,p,m,z,p,m,z,z,z,z,z,z⟩
    ⟨z,z,p,z,m,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,z,p,z,p,z,z,m,z,z⟩
    ⟨z,m,z,z,z,z,z,p,z,p,m,z,z⟩
    ⟨p,m,p,z,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,p,z,z,p,z,z,z,z,z,m,z⟩
    ⟨p,m,z,z,z,z,z,z,z,p,z,m,z⟩
    ⟨z,z,z,m,z,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,z,p,z,m,z,m,z,p,z,z,m,z⟩
    ⟨z,m,p,m,z,p,z,z,z,z,z,z,z⟩
    ⟨p,m,z,m,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,z,p,z,z,p,z,m,z,z⟩
    ⟨p,z,p,m,m,z,m,z,p,z,z,z,z⟩
    ⟨z,m,p,z,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,m,p,z,z,p,p,z,z,z,z,m,z⟩
    ⟨z,m,z,z,z,z,p,z,z,p,z,m,z⟩
    ⟨m,z,z,m,z,p,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,m,z,z,z,p,z,z,m,z⟩
    ⟨m,m,p,m,z,p,p,z,z,z,z,z,z⟩
    ⟨z,m,z,m,z,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,z,m,z,p,p,z,p,z,m,z,z⟩
    ⟨z,z,p,m,m,z,z,z,p,z,z,z,z⟩
    ⟨m,m,p,z,m,m,p,p,z,p,z,z,z⟩))))
theorem case_mpm_ok : ∀ d e f g, valid m p m d e f g (case_mpm d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid m p m d e f g (case_mpm d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_mpz (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,z,p,p,z,m,z,z,m,z,z⟩
    ⟨p,z,p,z,z,z,m,m,z,z,z,z,z⟩
    ⟨z,m,p,p,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,p,z,z,z,z,z,z,m,z,z⟩
    ⟨z,z,z,p,z,m,z,z,z,p,m,z,z⟩
    ⟨p,z,p,m,z,z,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,p,p,z,m,z,p,z,z,m,z,z⟩
    ⟨m,z,p,z,z,z,z,z,z,z,m,p,z⟩
    ⟨z,z,z,z,z,m,z,z,z,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,p,p,z,m,z,z,z,z,z,m,z⟩
    ⟨z,z,p,z,z,z,z,m,z,z,z,z,z⟩
    ⟨p,z,z,z,z,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,z,p,z,z,z,m,z,z⟩
    ⟨p,m,p,z,z,m,z,z,z,z,z,z,z⟩
    ⟨z,z,p,m,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨m,m,p,p,z,m,p,p,z,z,m,z,z⟩
    ⟨z,m,z,m,p,z,p,z,z,z,m,p,z⟩
    ⟨p,m,p,m,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,p,p,z,m,p,z,z,z,z,m,z⟩
    ⟨m,z,p,z,z,z,p,m,z,z,z,z,z⟩
    ⟨z,z,z,z,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,z,p,m,z,z,z,m,p,m,z,z,z⟩
    ⟨z,m,p,z,z,m,p,z,z,z,z,z,z⟩
    ⟨m,z,p,m,z,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,z,z,z,z,m,p,z,p,z,m,z,z⟩
    ⟨m,p,z,m,z,z,p,m,p,z,m,p,z⟩
    ⟨z,m,p,m,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,m,p,p,z,z,m,z,z,z,z,m,z⟩
    ⟨z,z,p,z,z,p,m,m,z,z,z,z,z⟩
    ⟨p,z,z,z,z,z,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,p,z,z,z,z,m,z,z⟩
    ⟨p,m,p,z,z,z,m,z,z,z,z,z,z⟩
    ⟨z,z,p,p,m,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,z,z,z,p,z,z,m,z,z⟩
    ⟨z,m,z,p,z,m,z,p,z,p,m,z,z⟩
    ⟨p,m,p,m,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,p,p,z,z,z,z,z,z,z,m,z⟩
    ⟨m,z,p,z,z,p,z,m,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,z,p,p,p,z,z,z,m,z,z⟩
    ⟨z,m,p,z,z,z,z,z,z,z,z,z,z⟩
    ⟨p,m,z,z,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,z,z,p,z,m,z,z⟩
    ⟨p,z,p,z,m,m,m,z,p,z,z,z,z⟩
    ⟨z,m,p,m,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,m,p,p,z,z,p,z,z,z,z,m,z⟩
    ⟨z,m,z,m,p,p,p,m,z,z,z,z,z⟩
    ⟨m,z,z,z,z,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,p,m,m,z,z,p,z,z,m,z⟩
    ⟨m,m,p,z,z,z,p,z,z,z,z,z,z⟩
    ⟨z,m,z,z,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,m,z,z,z,z,p,m,z,z,z⟩
    ⟨z,z,p,z,m,m,z,z,p,z,z,z,z⟩
    ⟨m,m,p,m,z,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,m,p,p,z,p,m,z,z,z,z,m,z⟩
    ⟨m,z,p,z,z,z,z,z,z,p,z,z,m⟩
    ⟨z,z,z,z,z,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,z,p,m,z,z,m,z,p,z,z,z,m⟩
    ⟨z,m,p,z,z,p,m,z,z,z,z,z,z⟩
    ⟨p,m,z,z,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,p,m,z,p,z,m,z,z⟩
    ⟨m,m,z,p,z,z,z,p,z,p,m,z,z⟩
    ⟨z,m,p,p,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,m,p,p,z,p,z,z,z,z,z,m,z⟩
    ⟨z,m,z,p,z,z,z,z,z,p,z,m,z⟩
    ⟨m,z,z,z,z,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,z,z,z,z,p,z,z,z,m⟩
    ⟨m,m,p,z,z,p,z,z,z,z,z,z,z⟩
    ⟨z,m,z,z,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,z,z,z,p,z,z,p,z,m,z,z⟩
    ⟨z,z,p,z,m,z,m,z,p,z,z,z,z⟩
    ⟨m,m,p,p,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,z,z,p,z,m,p,z,z,m,z⟩
    ⟨m,m,z,p,z,z,p,z,z,p,z,m,z⟩
    ⟨z,m,m,m,p,p,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,z,z,z,p,z,z,m,z⟩
    ⟨z,z,z,m,z,p,z,m,p,z,z,z,z⟩
    ⟨m,m,z,z,z,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,m,z,p,z,z,p,m,z,z,z⟩
    ⟨p,m,z,m,z,z,z,z,p,z,z,z,z⟩
    ⟨z,z,z,z,m,m,z,z,p,p,z,z,z⟩))))
theorem case_mpz_ok : ∀ d e f g, valid m p z d e f g (case_mpz d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid m p z d e f g (case_mpz d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_mpp (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,m,p,z,p,m,z,z,z,z,z,z,m⟩
    ⟨z,z,p,p,z,z,m,m,z,z,z,z,z⟩
    ⟨p,z,z,p,z,m,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,p,p,z,z,z,z,z,m,z,z⟩
    ⟨p,m,p,p,z,m,m,z,z,z,z,z,z⟩
    ⟨z,z,p,z,z,z,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,z,z,p,z,m,m,z,p,z,m,z,z⟩
    ⟨z,m,z,z,p,z,z,z,z,z,m,p,z⟩
    ⟨p,m,p,z,z,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,p,z,p,p,z,m,z,m,z,z,z⟩
    ⟨m,z,p,p,z,z,z,m,z,z,z,z,z⟩
    ⟨z,z,z,p,z,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,p,p,z,p,z,z,z,m,z,z⟩
    ⟨z,m,p,p,z,m,z,z,z,z,z,z,z⟩
    ⟨m,z,p,z,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,z,z,p,z,m,z,z,p,z,m,z,z⟩
    ⟨m,m,z,z,p,z,p,z,z,z,m,p,z⟩
    ⟨z,m,p,z,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,m,p,z,p,p,p,m,z,m,z,z,z⟩
    ⟨z,m,z,z,p,z,p,m,z,z,z,z,z⟩
    ⟨m,z,z,p,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,z,z,m,p,m,z,z,z⟩
    ⟨m,m,p,p,z,m,p,z,z,z,z,z,z⟩
    ⟨z,m,z,m,p,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,p,z,z,m,z,z,p,m,z,z,z⟩
    ⟨z,z,p,m,z,z,z,m,p,m,z,p,z⟩
    ⟨m,m,p,z,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,m,p,z,p,z,z,z,z,z,z,z,m⟩
    ⟨m,z,p,p,z,p,m,m,z,z,z,z,z⟩
    ⟨z,z,z,p,z,z,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,p,p,p,z,z,z,z,m,z,z⟩
    ⟨z,m,p,p,z,z,m,z,z,z,z,z,z⟩
    ⟨p,m,z,p,z,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,p,z,z,m,z,p,z,m,z,z⟩
    ⟨p,z,m,p,z,m,m,z,p,p,m,z,z⟩
    ⟨z,m,p,z,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,m,p,z,p,z,p,z,z,z,z,z,m⟩
    ⟨z,m,z,z,p,p,z,m,z,z,z,z,z⟩
    ⟨m,z,z,p,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,m,z,z,p,z,z,z,m⟩
    ⟨m,m,p,p,z,z,z,z,z,z,z,z,z⟩
    ⟨z,m,z,p,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,z,z,z,m,z,p,m,z,z,z⟩
    ⟨z,z,p,p,m,m,m,z,p,z,z,z,z⟩
    ⟨m,m,p,z,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,z,z,z,m,p,z,z,m,z⟩
    ⟨m,m,z,z,p,p,p,m,z,z,z,z,z⟩
    ⟨z,m,m,z,p,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,p,z,m,z,z,p,z,z,m,z⟩
    ⟨z,z,z,z,z,z,z,m,p,z,z,z,z⟩
    ⟨m,m,z,p,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,z,z,z,p,m,z,z,z⟩
    ⟨p,m,z,z,z,m,z,z,p,z,z,z,z⟩
    ⟨z,z,z,m,z,z,z,m,p,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,m,p,z,p,p,z,z,z,z,z,z,m⟩
    ⟨z,m,z,z,p,z,z,z,z,p,z,z,m⟩
    ⟨m,z,z,p,z,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,z,m,z,p,z,z,z,m⟩
    ⟨m,m,p,p,z,p,m,z,z,z,z,z,z⟩
    ⟨z,m,z,p,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,z,p,z,p,m,z,p,z,m,z,z⟩
    ⟨z,z,m,p,z,z,m,z,p,p,m,z,z⟩
    ⟨m,m,p,z,z,p,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,z,p,m,m,p,z,z,m,z⟩
    ⟨m,m,z,z,p,z,p,z,z,p,z,z,m⟩
    ⟨z,m,m,z,p,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,z,z,z,p,z,z,z,m⟩
    ⟨z,z,z,z,z,p,m,m,p,z,z,z,z⟩
    ⟨m,m,z,p,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,p,m,z,p,m,z,z,z⟩
    ⟨p,m,z,z,z,z,m,z,p,z,z,z,z⟩
    ⟨z,z,z,p,m,m,m,z,p,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,p,z,p,z,m,p,z,z,m,z⟩
    ⟨z,z,m,p,z,z,z,m,p,p,z,m,z⟩
    ⟨m,m,m,z,p,p,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,p,z,z,z,z,p,z,z,m,z⟩
    ⟨m,z,z,z,z,p,z,m,p,z,z,z,z⟩
    ⟨z,z,m,z,z,z,z,m,p,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,z,p,z,z,p,m,z,z,z⟩
    ⟨z,m,z,z,z,z,z,z,p,z,z,z,z⟩
    ⟨p,m,m,z,z,m,z,z,p,p,z,z,z⟩))))
theorem case_mpp_ok : ∀ d e f g, valid m p p d e f g (case_mpp d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid m p p d e f g (case_mpp d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_zmm (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,z,p,z,z,p,z,z,m,m,z,z,z⟩
    ⟨p,z,z,z,z,z,z,z,m,z,z,z,z⟩
    ⟨z,p,z,p,m,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,p,m,z,z,z,z,z,z,z,m,z,z⟩
    ⟨z,z,p,p,m,m,z,p,m,z,z,z,z⟩
    ⟨p,z,z,m,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,p,z,p,m,m,z,p,z,z,m,z,z⟩
    ⟨p,p,m,m,z,z,z,z,z,z,m,p,z⟩
    ⟨z,z,p,z,m,m,z,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,p,z,p,m,m,z,z,z,z,z,m,z⟩
    ⟨z,z,z,z,z,z,p,z,m,z,z,z,z⟩
    ⟨p,z,m,z,z,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,p,z,m,z,z,z,z,m,z,z,z⟩
    ⟨p,p,z,z,m,m,z,z,z,z,z,z,z⟩
    ⟨z,z,z,m,z,z,p,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,z,p,z,m,m,z,p,z,m,z,z,z⟩
    ⟨z,p,p,m,m,z,z,z,z,m,z,p,z⟩
    ⟨p,p,z,m,m,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,z,p,m,m,p,z,z,z,z,m,z⟩
    ⟨p,p,m,m,z,z,p,m,z,z,z,z,z⟩
    ⟨z,z,p,z,m,m,p,z,m,z,p,z,z⟩)
    (pick g
    ⟨p,z,z,m,z,z,p,z,z,m,z,z,z⟩
    ⟨z,p,z,z,m,m,p,z,z,z,z,z,z⟩
    ⟨p,p,m,z,m,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨z,z,p,z,m,m,p,p,z,m,z,z,z⟩
    ⟨m,p,p,m,m,z,p,z,z,m,z,p,z⟩
    ⟨z,p,z,m,m,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,p,z,m,z,z,z,z,z,z,z,z,m⟩
    ⟨z,z,z,z,z,p,z,z,m,z,z,z,z⟩
    ⟨p,z,m,z,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,m,z,z,p,z,z,z,z,m,z,z⟩
    ⟨p,p,z,z,m,z,m,z,z,z,z,z,z⟩
    ⟨z,z,z,p,m,m,z,p,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,m,z,z,z,z,p,z,z,m,z,z⟩
    ⟨z,p,m,p,m,m,z,p,z,p,m,z,z⟩
    ⟨p,p,z,m,m,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,z,p,m,z,z,z,z,z,z,m,z⟩
    ⟨p,p,m,m,z,p,z,m,z,z,z,z,z⟩
    ⟨z,z,m,z,z,z,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,z,m,z,p,z,z,z,m,z,z,z⟩
    ⟨z,p,z,z,m,z,z,z,z,z,z,z,z⟩
    ⟨p,p,m,z,m,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,m,z,z,p,z,m,z,z,z⟩
    ⟨p,z,z,z,m,m,z,p,z,z,z,z,z⟩
    ⟨z,p,z,m,m,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,m,z,z,z,p,z,z,z,z,m,z⟩
    ⟨z,p,m,m,z,p,p,m,z,z,z,z,z⟩
    ⟨p,p,z,m,m,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,m,z,p,p,z,z,m,z,z,z⟩
    ⟨p,z,m,m,z,z,p,z,z,z,z,z,z⟩
    ⟨z,p,m,z,m,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,m,z,z,p,p,z,m,z,z,z⟩
    ⟨z,z,z,z,m,m,p,p,z,z,z,z,z⟩
    ⟨m,p,z,m,m,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,p,z,m,z,p,z,z,z,z,z,z,m⟩
    ⟨p,p,m,m,z,z,z,z,z,p,z,z,m⟩
    ⟨z,z,m,z,z,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,z,m,z,z,z,p,z,z,z,z,m⟩
    ⟨z,p,z,z,m,p,m,z,z,z,z,z,z⟩
    ⟨p,p,m,z,m,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,m,z,z,p,z,p,z,z,m,z,z⟩
    ⟨p,z,z,z,m,z,m,p,z,z,z,z,z⟩
    ⟨z,p,z,m,m,p,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,m,z,z,p,z,z,z,z,z,m,z⟩
    ⟨z,p,m,p,m,z,z,z,z,p,z,m,z⟩
    ⟨m,z,m,z,z,p,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,p,m,z,z,p,z,z,z,m,z⟩
    ⟨p,z,m,m,z,p,z,z,z,z,z,z,z⟩
    ⟨z,p,m,z,m,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,m,z,p,z,p,z,m,z,z,z⟩
    ⟨z,z,z,z,m,z,z,p,z,z,z,z,z⟩
    ⟨p,z,m,z,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,z,z,p,p,z,z,z,z,m,z⟩
    ⟨m,p,m,p,m,z,p,z,z,p,z,m,z⟩
    ⟨z,p,z,m,m,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨p,m,m,z,z,z,p,p,z,z,z,m,z⟩
    ⟨z,z,m,m,z,p,p,z,z,z,z,z,z⟩
    ⟨m,p,m,z,m,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,m,z,p,p,p,z,m,z,z,z⟩
    ⟨m,z,z,z,m,z,p,p,z,z,z,z,z⟩
    ⟨z,z,m,z,m,m,p,p,z,p,z,z,z⟩))))
theorem case_zmm_ok : ∀ d e f g, valid z m m d e f g (case_zmm d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid z m m d e f g (case_zmm d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_zmz (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,p,z,z,z,m,z,z,z,z,z,z,m⟩
    ⟨z,z,z,p,z,z,z,z,m,z,z,z,z⟩
    ⟨p,z,m,p,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,m,p,z,z,z,z,z,z,m,z,z⟩
    ⟨p,p,z,p,m,m,m,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,z,m,p,z,m,z,p,z,z,m,z,z⟩
    ⟨z,p,m,z,z,z,z,z,z,z,m,p,z⟩
    ⟨p,p,z,z,m,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,z,z,z,p,z,m,z,m,z,z,z⟩
    ⟨p,p,m,z,z,z,z,m,z,z,z,z,z⟩
    ⟨z,z,m,p,z,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,z,z,z,z,z,z,z,m,z,z,z⟩
    ⟨z,p,z,p,m,m,z,z,z,z,z,z,z⟩
    ⟨p,p,m,m,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,z,p,p,m,m,z,p,z,m,z,z,z⟩
    ⟨p,z,z,m,z,z,z,z,z,m,z,p,z⟩
    ⟨z,p,z,z,m,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,m,p,z,m,p,z,z,z,z,m,z⟩
    ⟨z,p,m,z,z,z,p,m,z,z,z,z,z⟩
    ⟨p,p,z,z,m,m,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,p,z,z,m,z,z,z⟩
    ⟨p,z,m,z,z,m,p,z,z,z,z,z,z⟩
    ⟨z,p,m,m,z,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,z,z,z,m,p,p,z,m,z,z,z⟩
    ⟨z,z,z,m,z,z,p,z,z,m,z,p,z⟩
    ⟨p,z,m,m,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,p,z,z,z,z,z,z,z,z,z,z,m⟩
    ⟨p,p,m,z,z,p,m,m,z,z,z,z,z⟩
    ⟨z,z,m,p,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,z,z,z,p,m,z,z,m,z,z,z⟩
    ⟨z,p,z,p,m,z,m,z,z,z,z,z,z⟩
    ⟨p,p,m,p,m,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,m,p,z,z,z,p,z,z,m,z,z⟩
    ⟨p,z,z,p,m,m,m,p,z,z,z,z,z⟩
    ⟨z,p,z,z,m,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,m,p,z,z,z,z,z,z,z,m,z⟩
    ⟨z,p,m,z,z,p,z,m,z,z,z,z,z⟩
    ⟨m,z,m,p,z,z,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,p,z,z,z,m,z,z,z⟩
    ⟨p,z,m,z,z,z,z,z,z,z,z,z,z⟩
    ⟨z,p,m,p,m,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,z,z,p,z,m,z,z,z⟩
    ⟨z,z,z,p,m,m,z,p,z,z,z,z,z⟩
    ⟨p,z,m,m,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,p,z,z,p,z,z,z,z,m,z⟩
    ⟨m,p,m,z,z,p,p,m,z,z,z,z,z⟩
    ⟨z,p,z,z,m,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,z,z,p,p,z,z,m,z,z,z⟩
    ⟨z,z,m,z,z,z,p,z,z,z,z,z,z⟩
    ⟨m,p,m,p,m,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,z,z,p,p,z,m,z,z,z⟩
    ⟨p,m,m,z,z,m,p,p,z,z,z,z,z⟩
    ⟨z,z,m,m,z,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,p,z,z,z,p,z,z,z,z,z,z,m⟩
    ⟨z,p,m,z,z,z,z,z,z,p,z,z,m⟩
    ⟨m,z,m,p,z,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,z,p,z,z,z,z,m⟩
    ⟨p,z,m,z,z,p,m,z,z,z,z,z,z⟩
    ⟨z,p,m,p,m,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,p,m,p,z,m,z,z,z⟩
    ⟨z,z,z,p,m,z,m,p,z,z,z,z,z⟩
    ⟨p,z,m,p,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,p,z,p,z,z,z,z,z,m,z⟩
    ⟨m,p,m,z,z,z,p,z,z,p,z,z,m⟩
    ⟨z,m,z,z,z,p,z,z,m,z,p,z,z⟩)
    (pick g
    ⟨p,m,m,p,z,z,z,p,z,z,z,m,z⟩
    ⟨z,z,m,z,z,p,z,z,z,z,z,z,z⟩
    ⟨m,p,m,p,m,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,z,p,z,p,z,m,z,z,z⟩
    ⟨p,m,m,z,z,z,z,p,z,z,z,z,z⟩
    ⟨z,z,m,p,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,m,p,z,p,p,z,z,z,z,m,z⟩
    ⟨z,z,z,p,m,z,z,z,z,z,p,m,z⟩
    ⟨p,z,m,m,z,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,m,p,z,z,p,p,z,z,z,m,z⟩
    ⟨m,z,m,z,z,p,p,z,z,z,z,z,z⟩
    ⟨z,z,z,z,m,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,z,z,p,p,p,z,m,z,z,z⟩
    ⟨z,m,m,z,z,z,p,p,z,z,z,z,z⟩
    ⟨m,z,m,p,m,m,p,p,z,p,z,z,z⟩))))
theorem case_zmz_ok : ∀ d e f g, valid z m z d e f g (case_zmz d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid z m z d e f g (case_zmz d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_zmp (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,p,z,p,z,m,z,z,z,z,z,z,m⟩
    ⟨p,p,m,p,z,z,m,m,z,z,z,z,z⟩
    ⟨z,z,m,z,p,p,z,m,m,z,z,p,z⟩)
    (pick g
    ⟨p,z,z,p,z,z,m,z,z,m,z,z,z⟩
    ⟨z,p,z,z,z,m,z,z,z,z,z,p,m⟩
    ⟨p,p,m,z,z,z,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,z,m,z,p,p,z,z,z,m,m,p,z⟩
    ⟨p,z,z,z,z,z,m,z,z,m,z,p,z⟩
    ⟨z,p,z,p,m,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,p,z,p,z,p,z,m,z,m,z,z,z⟩
    ⟨z,p,m,p,z,z,z,m,z,z,z,z,z⟩
    ⟨p,m,z,p,z,m,z,z,m,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,p,z,z,z,z,z,m,z,z,z⟩
    ⟨p,z,m,p,z,m,z,z,z,z,z,z,z⟩
    ⟨z,p,m,z,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,z,p,z,m,z,p,z,m,z,z,z⟩
    ⟨z,z,z,z,z,z,z,z,z,m,z,p,z⟩
    ⟨p,z,m,z,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,z,p,p,p,m,z,m,z,z,z⟩
    ⟨m,p,m,p,z,z,p,m,z,z,z,z,z⟩
    ⟨z,p,z,p,m,m,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,p,z,z,p,z,z,m,z,z,z⟩
    ⟨z,z,m,p,z,m,p,z,z,z,z,z,z⟩
    ⟨m,p,m,z,z,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,z,p,z,m,p,p,z,m,z,z,z⟩
    ⟨m,z,z,z,z,z,p,z,z,m,z,p,z⟩
    ⟨z,z,m,z,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,p,z,p,z,z,z,z,z,z,z,z,m⟩
    ⟨z,p,m,p,z,p,m,m,z,z,z,z,z⟩
    ⟨p,m,z,p,z,z,m,z,m,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,p,z,p,m,z,z,m,z,z,z⟩
    ⟨p,z,m,p,z,z,m,z,z,z,z,z,z⟩
    ⟨z,p,m,z,z,p,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,z,p,z,z,m,p,z,m,z,z,z⟩
    ⟨z,z,z,z,z,p,m,z,z,m,z,p,z⟩
    ⟨p,z,m,z,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,z,p,z,p,z,z,z,z,z,m⟩
    ⟨m,p,m,p,z,p,z,m,z,z,z,z,z⟩
    ⟨z,m,z,p,z,z,z,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,p,z,p,z,z,z,m,z,z,z⟩
    ⟨z,z,m,p,z,z,z,z,z,z,z,z,z⟩
    ⟨p,z,z,p,m,m,m,z,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,z,p,z,z,z,p,z,m,z,z,z⟩
    ⟨p,m,m,p,z,m,z,p,z,z,z,z,z⟩
    ⟨z,z,m,z,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,z,p,z,z,z,z,z,m,p,m,z⟩
    ⟨z,z,z,z,z,p,z,m,z,m,p,z,z⟩
    ⟨p,z,m,z,z,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,m,z,p,p,p,z,z,m,z,z,z⟩
    ⟨m,z,m,p,z,z,p,z,z,z,z,z,z⟩
    ⟨z,z,z,p,m,m,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,p,z,z,p,p,z,m,z,z,z⟩
    ⟨z,m,m,p,z,m,p,p,z,z,z,z,z⟩
    ⟨m,z,m,z,z,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,m,z,p,p,z,z,z,z,z,z,m⟩
    ⟨m,p,m,p,z,z,z,z,z,p,z,z,m⟩
    ⟨z,m,z,p,z,p,m,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,p,z,z,z,p,z,z,z,z,m⟩
    ⟨z,z,m,p,z,p,m,z,z,z,z,z,z⟩
    ⟨m,p,m,z,z,z,z,z,z,p,z,p,m⟩)
    (pick g
    ⟨z,m,z,p,z,p,m,p,z,m,z,z,z⟩
    ⟨p,m,m,p,z,z,m,p,z,z,z,z,z⟩
    ⟨z,z,m,z,z,p,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,m,z,p,p,p,z,z,z,z,z,m⟩
    ⟨z,z,z,z,z,z,z,z,z,z,p,z,m⟩
    ⟨p,z,m,z,z,p,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,m,z,p,z,p,p,z,z,z,z,m⟩
    ⟨m,z,m,p,z,p,z,z,z,z,z,z,z⟩
    ⟨z,z,z,p,m,z,m,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,p,z,p,z,p,z,m,z,z,z⟩
    ⟨z,m,m,p,z,z,z,p,z,z,z,z,z⟩
    ⟨p,m,z,p,m,m,m,p,z,z,p,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,p,z,p,z,z,z,m,p,m,z⟩
    ⟨p,m,m,p,z,z,z,z,z,z,p,m,z⟩
    ⟨z,z,m,z,z,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,p,m,z,z,z,p,z,p,z,z,z,m⟩
    ⟨z,m,z,z,z,p,z,z,z,m,p,z,z⟩
    ⟨p,m,m,z,z,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,z,z,p,z,z,p,m,z,z,z⟩
    ⟨m,m,m,p,z,z,p,p,z,z,z,z,z⟩
    ⟨z,m,z,p,m,m,z,p,z,z,p,z,z⟩))))
theorem case_zmp_ok : ∀ d e f g, valid z m p d e f g (case_zmp d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid z m p d e f g (case_zmp d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_zzm (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,p,p,m,z,m,z,z,z,z,z,z,m⟩
    ⟨z,z,p,z,z,z,z,z,m,z,z,z,z⟩
    ⟨p,z,z,z,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,z,z,z,z,z,z,z,m,z,z⟩
    ⟨p,p,p,z,m,m,m,z,z,z,z,z,z⟩
    ⟨z,z,p,m,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,z,z,z,z,m,z,p,z,z,m,z,z⟩
    ⟨z,p,z,m,z,z,z,z,z,z,m,p,z⟩
    ⟨p,p,p,m,m,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,p,p,m,m,z,z,z,z,z,m,z⟩
    ⟨p,p,z,m,z,z,z,m,z,z,z,z,z⟩
    ⟨z,z,z,z,z,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,p,m,z,z,z,z,z,m,z,z,z⟩
    ⟨z,p,p,z,m,m,z,z,z,z,z,z,z⟩
    ⟨m,z,p,m,z,z,p,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,z,z,z,z,m,p,p,z,z,m,z,z⟩
    ⟨m,p,z,m,z,z,p,z,z,z,m,p,z⟩
    ⟨z,p,p,m,m,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,z,z,z,m,p,z,z,z,z,m,z⟩
    ⟨z,p,z,m,z,z,p,m,z,z,z,z,z⟩
    ⟨p,p,m,m,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,z,z,p,z,z,m,z,z,z⟩
    ⟨p,z,z,m,z,m,p,z,z,z,z,z,z⟩
    ⟨z,p,z,z,m,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨p,m,p,m,z,m,p,p,z,m,z,z,z⟩
    ⟨z,z,p,z,m,z,z,z,z,m,z,z,p⟩
    ⟨m,p,p,m,m,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,p,p,m,z,z,z,z,z,z,z,z,m⟩
    ⟨p,p,z,m,z,p,m,m,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,z,z,z,p,z,z,z,z,m,z,z⟩
    ⟨z,p,p,z,m,z,m,z,z,z,z,z,z⟩
    ⟨p,p,z,z,m,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,z,p,z,z,m,z,z⟩
    ⟨p,z,p,z,m,m,m,p,z,z,z,z,z⟩
    ⟨z,p,p,m,m,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,z,z,z,z,z,z,z,z,z,m,z⟩
    ⟨z,p,z,m,z,p,z,m,z,z,z,z,z⟩
    ⟨p,p,m,m,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,z,p,z,z,z,m,z,z,z⟩
    ⟨p,z,z,m,z,z,z,z,z,z,z,z,z⟩
    ⟨z,p,z,z,m,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,m,z,z,z,p,z,m,z,z,z⟩
    ⟨z,z,p,z,m,m,z,p,z,z,z,z,z⟩
    ⟨m,p,p,m,m,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,z,z,z,p,z,z,z,z,m,z⟩
    ⟨m,p,z,m,z,p,p,m,z,z,z,z,z⟩
    ⟨z,p,m,m,z,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,m,z,p,p,z,z,m,z,z,z⟩
    ⟨z,z,z,m,z,z,p,z,z,z,z,z,z⟩
    ⟨p,z,m,m,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,m,z,z,p,p,z,m,z,z,z⟩
    ⟨p,m,z,m,z,m,p,p,z,z,z,z,z⟩
    ⟨z,z,z,z,m,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,z,z,z,z,p,m,z,z,z,z,m,z⟩
    ⟨z,p,z,m,z,z,z,z,z,p,z,z,m⟩
    ⟨m,z,z,z,z,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,z,z,z,p,z,z,z,z,m⟩
    ⟨p,z,z,m,z,p,m,z,z,z,z,z,z⟩
    ⟨z,p,z,z,m,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,z,z,z,p,z,p,z,z,m,z,z⟩
    ⟨z,z,p,z,m,z,m,p,z,z,z,z,z⟩
    ⟨p,z,z,z,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,z,z,p,z,z,z,z,z,m,z⟩
    ⟨p,z,m,z,z,z,z,z,z,p,z,m,z⟩
    ⟨z,p,m,m,z,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,z,z,z,z,z,p,z,z,z,m,z⟩
    ⟨z,z,z,m,z,p,z,z,z,z,z,z,z⟩
    ⟨p,z,m,m,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,m,z,p,z,p,z,m,z,z,z⟩
    ⟨p,m,z,m,z,z,z,p,z,z,z,z,z⟩
    ⟨z,z,z,z,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,z,z,p,p,z,z,z,z,m,z⟩
    ⟨z,z,m,z,z,z,p,z,z,p,z,m,z⟩
    ⟨m,p,m,m,z,p,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,z,z,p,p,z,z,z,m,z⟩
    ⟨m,z,z,m,z,p,p,z,z,z,z,z,z⟩
    ⟨z,z,m,m,z,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,m,z,p,p,p,z,m,z,z,z⟩
    ⟨z,m,z,m,z,z,p,p,z,z,z,z,z⟩
    ⟨m,z,z,z,m,m,p,p,z,p,z,z,z⟩))))
theorem case_zzm_ok : ∀ d e f g, valid z z m d e f g (case_zzm d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid z z m d e f g (case_zzm d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_zzz (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,p,p,z,z,m,z,z,z,z,z,z,m⟩
    ⟨p,p,z,z,z,z,m,m,z,z,z,z,z⟩
    ⟨z,z,z,p,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,p,z,z,z,m,z,z,m,z,z,z⟩
    ⟨z,p,p,p,m,m,m,z,z,z,z,z,z⟩
    ⟨p,p,z,m,z,z,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,z,z,p,z,m,z,p,z,z,m,z,z⟩
    ⟨m,p,z,z,z,z,z,z,z,z,m,p,z⟩
    ⟨z,p,p,z,m,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,z,p,z,m,z,z,z,z,z,m,z⟩
    ⟨z,p,z,z,z,z,z,m,z,z,z,z,z⟩
    ⟨p,p,m,z,z,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,z,z,z,z,m,z,z,z⟩
    ⟨p,z,z,z,z,m,z,z,z,z,z,z,z⟩
    ⟨z,p,z,m,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,p,z,z,m,z,p,z,m,z,z,z⟩
    ⟨z,z,p,m,z,z,z,z,z,m,z,p,z⟩
    ⟨p,z,z,m,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,z,m,p,z,z,z,z,m,z⟩
    ⟨m,p,z,z,z,z,p,m,z,z,z,z,z⟩
    ⟨z,p,m,z,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,z,p,z,z,m,z,z,z⟩
    ⟨z,z,z,z,z,m,p,z,z,z,z,z,z⟩
    ⟨m,p,z,m,z,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,p,z,z,m,p,p,z,m,z,z,z⟩
    ⟨m,z,p,m,z,z,p,z,z,m,z,p,z⟩
    ⟨z,z,z,m,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,p,p,z,z,z,z,z,z,z,z,z,m⟩
    ⟨z,p,z,z,z,p,m,m,z,z,z,z,z⟩
    ⟨p,p,m,z,z,z,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,p,m,z,z,m,z,z,z⟩
    ⟨p,z,z,z,z,z,m,z,z,z,z,z,z⟩
    ⟨z,p,z,p,m,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,z,z,z,m,p,z,m,z,z,z⟩
    ⟨z,z,p,p,m,m,m,p,z,z,z,z,z⟩
    ⟨p,z,z,m,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,z,z,z,z,z,z,z,m,z⟩
    ⟨m,p,z,z,z,p,z,m,z,z,z,z,z⟩
    ⟨z,p,m,z,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,p,z,z,z,m,z,z,z⟩
    ⟨z,z,z,z,z,z,z,z,z,z,z,z,z⟩
    ⟨p,z,m,z,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,z,z,p,z,m,z,z,z⟩
    ⟨p,m,z,z,z,m,z,p,z,z,z,z,z⟩
    ⟨z,z,z,m,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,p,z,z,p,z,z,z,z,m,z⟩
    ⟨z,z,m,m,p,p,p,m,z,z,z,z,z⟩
    ⟨m,p,m,z,z,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,m,p,p,p,z,z,m,z,z,z⟩
    ⟨m,z,z,z,z,z,p,z,z,z,z,z,z⟩
    ⟨z,z,m,z,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,z,z,p,p,z,m,z,z,z⟩
    ⟨z,m,z,z,z,m,p,p,z,z,z,z,z⟩
    ⟨m,z,z,m,z,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,p,z,p,m,z,z,z,z,m,z⟩
    ⟨m,p,z,z,z,z,z,z,z,p,z,z,m⟩
    ⟨z,p,m,z,z,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,z,z,p,z,z,z,z,m⟩
    ⟨z,z,z,z,z,p,m,z,z,z,z,z,z⟩
    ⟨p,z,m,z,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,p,m,p,z,m,z,z,z⟩
    ⟨p,m,z,z,z,z,m,p,z,z,z,z,z⟩
    ⟨z,z,z,p,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,p,z,p,z,z,z,z,z,m,z⟩
    ⟨z,z,m,p,z,z,z,z,z,p,z,m,z⟩
    ⟨m,p,m,z,z,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,p,z,z,z,p,z,z,z,m,z⟩
    ⟨m,z,z,z,z,p,z,z,z,z,z,z,z⟩
    ⟨z,z,m,z,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,z,p,z,p,z,m,z,z,z⟩
    ⟨z,m,z,z,z,z,z,p,z,z,z,z,z⟩
    ⟨p,m,m,z,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,m,z,p,p,p,z,z,z,z,m,z⟩
    ⟨m,z,m,p,z,z,p,z,z,p,z,m,z⟩
    ⟨z,z,z,m,z,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,p,z,z,p,p,z,z,z,m,z⟩
    ⟨z,m,m,m,p,p,p,z,z,z,z,z,z⟩
    ⟨m,z,m,z,z,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,z,p,z,z,p,m,z,z,z⟩
    ⟨m,m,z,z,z,z,p,p,z,z,z,z,z⟩
    ⟨z,m,m,z,z,m,p,p,z,p,z,z,z⟩))))
theorem case_zzz_ok : ∀ d e f g, valid z z z d e f g (case_zzz d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid z z z d e f g (case_zzz d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_zzp (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨m,p,p,p,z,m,z,z,z,z,z,z,m⟩
    ⟨z,p,z,p,z,z,m,m,z,z,z,z,z⟩
    ⟨p,p,m,p,z,m,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,p,z,z,m,z,z,m,z,z,z⟩
    ⟨p,z,z,p,z,m,m,z,z,z,z,z,z⟩
    ⟨z,p,z,z,z,z,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,p,p,z,m,m,p,z,m,z,z,z⟩
    ⟨z,z,p,z,z,z,m,z,z,m,z,p,z⟩
    ⟨p,z,z,z,z,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,z,p,p,z,m,z,m,z,z,z⟩
    ⟨m,p,z,p,z,z,z,m,z,z,z,z,z⟩
    ⟨z,p,m,p,z,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,p,z,z,z,z,z,m,z,z,z⟩
    ⟨z,z,z,p,z,m,z,z,z,z,z,z,z⟩
    ⟨m,p,z,z,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,p,p,z,m,z,p,z,m,z,z,z⟩
    ⟨m,z,p,z,z,z,z,z,z,m,z,p,z⟩
    ⟨z,z,z,z,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,m,p,p,m,p,z,z,z,z,m,z⟩
    ⟨z,z,m,z,p,z,p,m,z,z,z,z,z⟩
    ⟨m,p,m,p,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,z,p,z,z,m,z,z,z⟩
    ⟨m,z,z,p,z,m,p,z,z,z,z,z,z⟩
    ⟨z,z,m,m,p,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨m,m,p,p,z,m,p,p,z,m,z,z,z⟩
    ⟨z,m,z,m,p,z,p,z,z,m,z,p,z⟩
    ⟨m,z,z,z,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,z,p,z,z,z,z,z,z,z,m⟩
    ⟨m,p,z,p,z,p,m,m,z,z,z,z,z⟩
    ⟨z,p,m,p,z,z,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,p,z,p,m,z,z,m,z,z,z⟩
    ⟨z,z,z,p,z,z,m,z,z,z,z,z,z⟩
    ⟨p,z,m,p,z,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,p,z,z,m,p,z,m,z,z,z⟩
    ⟨p,m,z,p,z,m,m,p,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,m,p,p,z,z,z,z,z,z,m,z⟩
    ⟨z,z,m,z,p,p,z,m,z,z,z,z,z⟩
    ⟨m,p,m,p,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,p,z,z,z,m,z,z,z⟩
    ⟨m,z,z,p,z,z,z,z,z,z,z,z,z⟩
    ⟨z,z,m,p,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,z,z,z,p,z,m,z,z,z⟩
    ⟨z,m,z,p,z,m,z,p,z,z,z,z,z⟩
    ⟨m,z,z,z,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,m,p,p,z,p,z,z,z,z,m,z⟩
    ⟨m,z,m,z,p,p,p,m,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,z,p,p,p,z,z,m,z,z,z⟩
    ⟨z,m,m,z,p,z,p,z,z,z,z,z,z⟩
    ⟨m,z,m,p,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,z,z,p,m,z,z,z⟩
    ⟨m,m,z,p,z,m,p,p,z,z,z,z,z⟩
    ⟨z,m,m,m,p,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,z,z,z,p,p,z,z,z,z,z,z,m⟩
    ⟨z,z,m,z,p,z,z,z,z,p,z,z,m⟩
    ⟨m,p,m,p,z,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,z,z,p,z,z,z,z,m⟩
    ⟨m,z,z,p,z,p,m,z,z,z,z,z,z⟩
    ⟨z,z,m,p,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,z,p,m,p,z,m,z,z,z⟩
    ⟨z,m,z,p,z,z,m,p,z,z,z,z,z⟩
    ⟨p,m,m,p,z,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,m,p,p,p,z,z,z,z,z,m,z⟩
    ⟨m,z,m,z,p,z,p,z,z,p,z,z,m⟩
    ⟨z,z,z,z,z,p,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,z,p,z,p,p,z,z,z,z,m⟩
    ⟨z,m,m,z,p,p,z,z,z,z,z,z,z⟩
    ⟨m,z,m,p,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,p,m,z,p,m,z,z,z⟩
    ⟨m,m,z,p,z,z,z,p,z,z,z,z,z⟩
    ⟨z,m,m,p,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,m,m,p,p,p,p,z,z,z,z,m,z⟩
    ⟨z,m,z,p,z,z,z,z,z,z,p,m,z⟩
    ⟨m,z,z,z,z,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,p,z,z,z,z,p,z,z,m,z⟩
    ⟨m,m,m,z,p,p,p,z,z,z,z,z,z⟩
    ⟨z,m,z,z,z,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,z,z,p,z,z,p,m,z,z,z⟩
    ⟨z,z,m,z,z,z,z,z,p,z,z,z,z⟩
    ⟨m,m,m,p,z,m,p,p,z,p,z,z,z⟩))))
theorem case_zzp_ok : ∀ d e f g, valid z z p d e f g (case_zzp d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid z z p d e f g (case_zzp d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_zpm (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,p,z,m,p,p,z,m,z,z,m,z,z⟩
    ⟨p,p,p,m,z,z,m,m,z,z,z,z,z⟩
    ⟨z,z,p,z,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,p,z,z,z,z,z,z,z,m,z,z⟩
    ⟨z,p,z,z,z,m,z,z,z,p,m,z,z⟩
    ⟨m,z,z,m,p,z,p,z,m,p,m,p,z⟩)
    (pick g
    ⟨z,z,p,z,z,m,z,p,z,z,m,z,z⟩
    ⟨m,p,p,m,z,z,z,z,z,z,m,p,z⟩
    ⟨z,p,z,m,z,m,z,z,z,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,p,z,z,m,z,z,z,z,z,m,z⟩
    ⟨z,p,p,m,z,z,z,m,z,z,z,z,z⟩
    ⟨p,p,z,m,z,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,p,z,p,z,z,z,m,z,z⟩
    ⟨p,z,p,m,z,m,z,z,z,z,z,z,z⟩
    ⟨z,m,p,z,z,z,z,z,m,z,z,z,p⟩)
    (pick g
    ⟨m,z,p,z,z,m,p,p,z,z,m,z,z⟩
    ⟨z,z,z,z,z,z,z,z,z,z,m,z,p⟩
    ⟨m,p,z,m,z,m,p,z,z,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,p,z,z,m,p,z,z,z,z,m,z⟩
    ⟨m,p,p,m,z,z,p,m,z,z,z,z,z⟩
    ⟨z,p,z,m,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,z,z,z,z,z,z,m,z,m,p⟩
    ⟨z,z,p,m,z,m,p,z,z,z,z,z,z⟩
    ⟨p,z,z,m,z,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨z,p,z,m,z,m,p,z,p,z,m,z,z⟩
    ⟨p,m,p,m,z,z,z,z,z,m,z,z,p⟩
    ⟨z,z,p,z,m,m,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,z,p,z,z,z,m,z,z,z,z,m,z⟩
    ⟨z,p,p,m,z,p,m,m,z,z,z,z,z⟩
    ⟨p,p,z,m,z,z,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,p,p,z,z,z,z,m,z,z⟩
    ⟨p,z,p,m,z,z,m,z,z,z,z,z,z⟩
    ⟨z,p,p,z,m,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,z,z,p,z,z,m,z,z⟩
    ⟨z,z,z,z,z,m,z,p,z,p,m,z,z⟩
    ⟨m,p,z,m,z,z,z,z,z,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,p,z,z,z,z,z,z,z,z,m,z⟩
    ⟨m,p,p,m,z,p,z,m,z,z,z,z,z⟩
    ⟨z,p,z,m,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,z,m,p,p,p,z,z,z,m,z,z⟩
    ⟨z,z,p,m,z,z,z,z,z,z,z,z,z⟩
    ⟨p,z,z,m,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,m,p,z,p,p,z,z,m,z,z⟩
    ⟨p,m,p,m,z,m,z,p,z,z,z,z,z⟩
    ⟨z,z,p,z,m,z,m,z,z,z,z,z,p⟩))
    (pick f
    (pick g
    ⟨m,z,p,z,z,z,p,z,z,z,z,m,z⟩
    ⟨z,z,z,z,z,m,p,z,z,p,z,m,z⟩
    ⟨m,p,z,m,z,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,m,p,p,z,z,z,m,z⟩
    ⟨m,z,p,m,z,z,p,z,z,z,z,z,z⟩
    ⟨z,z,z,m,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,p,z,m,z,z,p,z,p,z,m,z,z⟩
    ⟨z,m,p,m,z,m,p,p,z,z,z,z,z⟩
    ⟨p,m,z,m,z,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,p,z,z,p,m,z,z,z,z,m,z⟩
    ⟨p,z,z,z,z,z,m,z,z,p,z,m,z⟩
    ⟨z,p,z,m,z,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,z,z,z,m,p,z,z,z,m,z⟩
    ⟨z,z,p,m,z,p,m,z,z,z,z,z,z⟩
    ⟨p,z,z,m,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,m,p,p,z,p,z,z,m,z,z⟩
    ⟨p,m,p,m,z,z,m,p,z,z,z,z,z⟩
    ⟨z,z,p,z,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,p,z,z,p,z,z,z,z,z,m,z⟩
    ⟨z,z,z,z,z,z,z,z,z,p,z,m,z⟩
    ⟨m,p,z,m,z,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,z,z,p,z,z,z,m,z⟩
    ⟨m,z,p,m,z,p,z,z,z,z,z,z,z⟩
    ⟨z,z,z,m,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,m,p,p,p,p,z,z,m,z,z⟩
    ⟨z,m,p,m,z,z,z,p,z,z,z,z,z⟩
    ⟨p,m,z,m,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,m,p,p,p,z,z,z,z,m,z⟩
    ⟨m,z,z,z,z,z,p,z,z,p,z,m,z⟩
    ⟨z,z,p,z,m,m,z,z,z,p,p,m,z⟩)
    (pick g
    ⟨m,m,p,z,z,z,p,p,z,z,z,m,z⟩
    ⟨z,m,z,z,z,m,p,p,z,p,z,m,z⟩
    ⟨m,z,z,m,z,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,m,m,z,p,p,z,z,m,z⟩
    ⟨m,m,p,m,z,z,p,p,z,z,z,z,z⟩
    ⟨z,m,z,m,z,m,p,p,z,p,z,z,z⟩))))
theorem case_zpm_ok : ∀ d e f g, valid z p m d e f g (case_zpm d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid z p m d e f g (case_zpm d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_zpz (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,z,p,p,z,m,m,z,z,z,z,m,z⟩
    ⟨z,p,p,z,z,z,m,m,z,z,z,z,z⟩
    ⟨p,p,z,z,z,m,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,p,z,z,z,z,z,m,z,z⟩
    ⟨p,z,p,z,z,m,m,z,z,z,z,z,z⟩
    ⟨z,p,p,m,z,z,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨m,z,p,p,z,m,z,p,z,z,m,z,z⟩
    ⟨z,z,z,m,p,z,z,z,z,z,m,p,z⟩
    ⟨p,z,p,m,z,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,p,p,z,m,z,z,z,z,z,m,z⟩
    ⟨m,p,p,z,z,z,z,m,z,z,z,z,z⟩
    ⟨z,p,z,z,z,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,m,p,z,z,z,z,m,z,z,z⟩
    ⟨z,z,p,z,z,m,z,z,z,z,z,z,z⟩
    ⟨m,p,p,m,z,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,z,z,p,m,p,p,z,z,m,z,z⟩
    ⟨m,z,z,m,p,z,p,z,z,z,m,p,z⟩
    ⟨z,z,p,m,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,p,p,z,m,p,z,z,z,z,m,z⟩
    ⟨z,z,z,m,p,z,p,m,z,z,z,z,z⟩
    ⟨m,p,z,z,z,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,m,p,z,p,z,z,m,z,z,z⟩
    ⟨m,z,p,z,z,m,p,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨p,z,p,m,z,m,z,z,p,m,z,z,z⟩
    ⟨z,m,p,z,z,z,z,z,z,m,z,z,p⟩
    ⟨m,z,p,m,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,p,p,z,z,m,z,z,z,z,m,z⟩
    ⟨m,p,p,z,z,p,m,m,z,z,z,z,z⟩
    ⟨z,p,z,z,z,z,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,z,z,p,p,z,z,z,z,m,z,z⟩
    ⟨z,z,p,z,z,z,m,z,z,z,z,z,z⟩
    ⟨p,z,z,z,z,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,z,z,p,z,z,m,z,z⟩
    ⟨p,m,p,z,z,m,m,p,z,z,z,z,z⟩
    ⟨z,z,p,m,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,p,p,z,z,z,z,z,z,z,m,z⟩
    ⟨z,z,z,m,p,p,z,m,z,z,z,z,z⟩
    ⟨m,p,z,z,z,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,m,p,p,z,z,z,m,z,z,z⟩
    ⟨m,z,p,z,z,z,z,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,z,p,z,p,p,z,z,m,z,z⟩
    ⟨z,m,p,z,z,m,z,p,z,z,z,z,z⟩
    ⟨m,z,p,m,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,z,p,z,p,z,z,z,z,m,z⟩
    ⟨m,z,z,m,p,p,p,m,z,z,z,z,z⟩
    ⟨z,z,m,m,p,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,m,p,p,p,z,z,m,z,z,z⟩
    ⟨z,m,z,m,p,z,p,z,z,z,z,z,z⟩
    ⟨m,z,z,z,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,z,z,z,z,p,m,z,z,z⟩
    ⟨m,m,p,z,z,m,p,p,z,z,z,z,z⟩
    ⟨z,m,z,z,z,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,z,p,p,z,p,m,z,z,z,z,m,z⟩
    ⟨z,z,z,p,z,z,m,z,z,p,z,m,z⟩
    ⟨m,p,z,z,z,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,p,z,z,m,p,z,z,z,m,z⟩
    ⟨m,z,p,z,z,p,m,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,z,p,p,z,p,z,z,m,z,z⟩
    ⟨z,m,p,z,z,z,m,p,z,z,z,z,z⟩
    ⟨p,m,z,z,z,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,z,p,p,z,z,z,z,z,m,z⟩
    ⟨m,z,z,p,z,z,z,z,z,p,z,m,z⟩
    ⟨z,z,m,m,p,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,p,z,z,z,p,z,z,z,m,z⟩
    ⟨z,m,z,m,p,p,z,z,z,z,z,z,z⟩
    ⟨m,z,z,z,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,z,p,m,z,p,m,z,z,z⟩
    ⟨m,m,p,z,z,z,z,p,z,z,z,z,z⟩
    ⟨z,m,z,z,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,m,z,z,p,p,p,z,z,z,z,m,z⟩
    ⟨z,m,m,z,p,z,p,z,z,p,z,m,z⟩
    ⟨m,z,m,m,p,p,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,z,z,p,z,z,m,z⟩
    ⟨m,m,z,m,p,p,p,z,z,z,z,z,z⟩
    ⟨z,m,m,m,p,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,m,z,p,z,z,p,m,z,z,z⟩
    ⟨z,z,z,m,z,z,z,z,p,z,z,z,z⟩
    ⟨m,m,z,z,z,m,p,p,z,p,z,z,z⟩))))
theorem case_zpz_ok : ∀ d e f g, valid z p z d e f g (case_zpz d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid z p z d e f g (case_zpz d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_zpp (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,z,p,z,p,m,z,z,z,z,z,z,m⟩
    ⟨m,p,p,p,z,z,m,m,z,z,z,z,z⟩
    ⟨z,p,z,p,z,m,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨p,m,p,z,p,z,m,z,z,m,z,z,z⟩
    ⟨z,z,p,p,z,m,m,z,z,z,z,z,z⟩
    ⟨m,p,p,z,z,z,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,z,p,p,m,z,p,z,z,m,z,z⟩
    ⟨m,z,z,z,p,z,z,z,z,z,m,p,z⟩
    ⟨z,z,p,z,z,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,m,z,p,p,m,z,z,z,z,z,m,z⟩
    ⟨z,z,z,z,p,z,z,m,z,z,z,z,z⟩
    ⟨m,p,z,p,z,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,p,z,z,z,z,m,z,z,z⟩
    ⟨m,z,p,p,z,m,z,z,z,z,z,z,z⟩
    ⟨z,z,z,m,p,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨m,m,z,p,p,m,p,p,z,z,m,z,z⟩
    ⟨z,m,p,m,p,z,z,z,z,m,z,p,z⟩
    ⟨m,z,p,z,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,p,p,m,p,z,z,z,z,m,z⟩
    ⟨m,z,z,z,p,z,p,m,z,z,z,z,z⟩
    ⟨z,z,m,z,p,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,p,z,p,z,z,m,z,z,z⟩
    ⟨z,m,z,z,p,m,p,z,z,z,z,z,z⟩
    ⟨m,z,z,m,p,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,z,p,z,z,m,z,z,p,m,z,z,z⟩
    ⟨m,m,p,m,p,z,p,z,z,m,z,p,z⟩
    ⟨z,m,z,m,p,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,z,p,z,p,z,z,z,z,z,z,z,m⟩
    ⟨z,z,z,z,p,p,m,m,z,z,z,z,z⟩
    ⟨m,p,z,p,z,z,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,p,p,m,z,z,m,z,z,z⟩
    ⟨m,z,p,p,z,z,m,z,z,z,z,z,z⟩
    ⟨z,z,z,p,z,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,z,p,p,z,z,p,z,z,m,z,z⟩
    ⟨z,m,p,p,z,m,m,p,z,z,z,z,z⟩
    ⟨m,z,p,z,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,p,p,z,z,z,z,z,z,m,z⟩
    ⟨m,z,z,z,p,p,z,m,z,z,z,z,z⟩
    ⟨z,z,m,z,p,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,p,p,z,z,z,m,z,z,z⟩
    ⟨z,m,z,z,p,z,z,z,z,z,z,z,z⟩
    ⟨m,z,z,p,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,z,m,z,p,m,z,z,z⟩
    ⟨m,m,p,p,z,m,z,p,z,z,z,z,z⟩
    ⟨z,m,z,m,p,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,m,z,p,p,z,p,z,z,z,z,m,z⟩
    ⟨z,m,m,p,p,m,p,z,z,p,z,m,z⟩
    ⟨m,z,m,z,p,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,p,z,m,z,z,p,z,z,m,z⟩
    ⟨m,m,z,z,p,z,p,z,z,z,z,z,z⟩
    ⟨z,m,m,z,p,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,z,z,z,p,m,z,z,z⟩
    ⟨z,z,z,z,z,m,z,z,p,z,z,z,z⟩
    ⟨m,m,z,m,p,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,m,z,p,p,p,m,z,z,z,z,m,z⟩
    ⟨m,z,z,z,p,z,z,z,z,p,z,z,m⟩
    ⟨z,z,m,z,p,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,p,z,z,p,z,z,z,z,m⟩
    ⟨z,m,z,z,p,p,m,z,z,z,z,z,z⟩
    ⟨m,z,z,p,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,m,z,p,p,m,z,p,z,m,z,z⟩
    ⟨m,m,p,p,z,z,m,p,z,z,z,z,z⟩
    ⟨z,m,z,p,z,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,m,z,p,p,p,z,z,z,z,z,m,z⟩
    ⟨z,m,m,p,p,z,z,z,z,p,z,m,z⟩
    ⟨m,z,m,z,p,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,p,z,z,m,z,p,z,z,m,z⟩
    ⟨m,m,z,z,p,p,z,z,z,z,z,z,z⟩
    ⟨z,m,m,z,p,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,p,m,z,p,m,z,z,z⟩
    ⟨z,z,z,z,z,z,m,z,p,z,z,z,z⟩
    ⟨m,m,z,p,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,z,p,p,z,m,p,z,z,m,z⟩
    ⟨m,m,m,p,p,z,p,z,z,p,z,m,z⟩
    ⟨z,m,z,m,p,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,p,z,z,z,z,p,z,z,m,z⟩
    ⟨z,z,m,m,p,p,z,m,p,z,z,z,z⟩
    ⟨m,m,m,z,p,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,m,p,p,z,z,p,m,z,z,z⟩
    ⟨m,z,z,z,z,z,z,z,p,z,z,z,z⟩
    ⟨z,z,m,z,z,m,z,z,p,p,z,z,z⟩))))
theorem case_zpp_ok : ∀ d e f g, valid z p p d e f g (case_zpp d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid z p p d e f g (case_zpp d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_pmm (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨m,p,p,z,z,p,z,z,m,m,z,z,z⟩
    ⟨z,p,z,z,z,z,z,z,m,z,z,z,z⟩
    ⟨p,p,m,z,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,z,z,p,m,m,z,z,z⟩
    ⟨p,z,z,z,z,m,z,p,m,z,z,z,z⟩
    ⟨z,p,z,m,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,p,m,z,z,m,z,p,z,z,m,z,z⟩
    ⟨z,z,p,m,z,z,z,p,m,m,z,p,z⟩
    ⟨p,z,z,m,z,m,z,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,m,p,p,p,z,m,m,z,z,z⟩
    ⟨m,p,z,z,z,z,p,z,m,z,z,z,z⟩
    ⟨z,p,m,z,z,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,p,z,m,z,z,z,z,z,m,z,z,z⟩
    ⟨z,z,z,z,z,m,p,p,m,z,z,z,z⟩
    ⟨m,p,z,m,z,z,p,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,p,p,z,m,m,z,p,z,m,z,z,z⟩
    ⟨m,z,p,m,z,z,p,p,m,m,z,p,z⟩
    ⟨z,z,z,m,z,m,p,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,p,m,z,z,m,p,z,z,z,z,m,z⟩
    ⟨z,z,p,m,z,z,p,z,m,m,p,z,z⟩
    ⟨p,z,z,m,z,m,p,z,m,z,p,z,z⟩)
    (pick g
    ⟨z,p,z,m,z,z,p,z,z,m,z,z,z⟩
    ⟨p,p,m,m,z,m,p,z,z,z,z,z,z⟩
    ⟨z,z,m,z,z,z,p,z,m,z,z,z,p⟩)
    (pick g
    ⟨p,z,z,m,z,m,p,p,z,m,z,z,z⟩
    ⟨z,p,z,z,m,z,z,z,z,m,z,z,p⟩
    ⟨p,p,m,z,m,m,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,p,z,z,z,p,m,z,z,m,z⟩
    ⟨m,p,z,z,z,p,z,z,m,z,z,z,z⟩
    ⟨z,p,m,z,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,p,z,m,z,p,m,z,z,m,z,z,z⟩
    ⟨z,z,z,z,z,z,z,p,m,z,z,z,z⟩
    ⟨p,z,m,z,z,m,z,p,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,m,z,z,z,z,p,z,z,m,z,z⟩
    ⟨p,p,z,z,m,m,m,p,z,z,z,z,z⟩
    ⟨z,z,z,m,z,z,z,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,p,m,z,z,z,z,z,z,z,z,m,z⟩
    ⟨z,z,m,m,p,p,p,z,m,z,z,z,z⟩
    ⟨m,p,m,z,z,z,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,m,z,p,z,z,z,m,z,z,z⟩
    ⟨p,p,m,m,z,z,z,z,z,z,z,z,z⟩
    ⟨z,z,m,z,z,m,p,p,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,z,m,z,z,z,p,z,m,z,z,z⟩
    ⟨z,p,z,z,m,m,z,p,z,z,z,z,z⟩
    ⟨m,z,z,m,z,z,p,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,m,z,z,z,p,z,z,z,z,m,z⟩
    ⟨p,p,z,z,m,m,z,z,z,z,p,m,z⟩
    ⟨z,z,z,m,z,z,p,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,p,z,m,z,p,p,z,z,m,z,z,z⟩
    ⟨z,p,m,m,z,z,p,z,z,z,z,z,z⟩
    ⟨p,p,z,m,m,m,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,m,z,z,p,p,z,m,z,z,z⟩
    ⟨p,z,m,m,z,m,p,p,z,z,z,z,z⟩
    ⟨z,p,m,z,m,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,p,m,z,z,p,m,z,z,z,z,m,z⟩
    ⟨z,z,m,p,z,z,z,p,m,p,z,m,z⟩
    ⟨m,p,m,z,z,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,m,z,z,z,p,z,z,z,z,m⟩
    ⟨p,p,m,m,z,p,m,z,z,z,z,z,z⟩
    ⟨z,z,m,z,z,z,z,p,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,z,m,z,p,m,p,z,m,z,z,z⟩
    ⟨z,p,z,z,m,z,m,p,z,z,z,z,z⟩
    ⟨p,p,m,z,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,p,m,z,z,p,z,z,z,z,z,m,z⟩
    ⟨m,z,m,p,z,z,p,p,m,p,z,m,z⟩
    ⟨z,z,z,m,z,p,z,z,m,z,p,z,z⟩)
    (pick g
    ⟨p,z,m,z,z,z,z,p,z,z,z,m,z⟩
    ⟨z,p,m,m,z,p,z,z,z,z,z,z,z⟩
    ⟨m,z,m,z,z,z,p,p,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,z,p,z,p,z,m,z,z,z⟩
    ⟨p,z,m,m,z,z,z,p,z,z,z,z,z⟩
    ⟨z,p,m,z,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,p,m,z,z,p,p,z,z,z,z,m,z⟩
    ⟨z,p,z,z,m,z,z,z,z,z,p,m,z⟩
    ⟨m,z,z,m,z,p,p,z,m,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,z,z,z,p,p,z,z,z,m,z⟩
    ⟨m,p,m,m,z,p,p,z,z,z,z,z,z⟩
    ⟨z,p,z,m,m,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,m,z,p,p,p,z,m,z,z,z⟩
    ⟨z,z,m,m,z,z,p,p,z,z,z,z,z⟩
    ⟨m,p,m,z,m,m,p,p,z,p,z,z,z⟩))))
theorem case_pmm_ok : ∀ d e f g, valid p m m d e f g (case_pmm d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid p m m d e f g (case_pmm d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_pmz (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,z,p,p,z,z,m,m,z,z,z⟩
    ⟨m,p,z,p,z,z,z,z,m,z,z,z,z⟩
    ⟨z,p,m,p,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,p,z,z,z,z,m,z,z,m,z,z,z⟩
    ⟨z,z,z,p,z,m,z,p,m,z,z,z,z⟩
    ⟨m,p,z,z,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,p,m,p,z,m,z,p,z,z,m,z,z⟩
    ⟨p,p,z,m,z,z,m,z,z,m,z,p,z⟩
    ⟨z,z,z,z,z,m,z,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,p,m,p,z,m,z,z,z,z,z,m,z⟩
    ⟨z,z,m,z,p,z,p,z,m,z,z,z,z⟩
    ⟨m,p,m,p,z,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,z,z,z,z,z,z,m,z,z,z⟩
    ⟨p,p,m,z,z,m,z,z,z,z,z,z,z⟩
    ⟨z,z,m,m,p,z,p,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,z,z,z,z,m,z,p,z,m,z,z,z⟩
    ⟨z,p,z,m,z,z,z,z,z,m,z,p,z⟩
    ⟨p,p,m,m,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,m,p,z,m,p,z,z,z,z,m,z⟩
    ⟨p,p,z,m,z,z,z,m,z,m,p,z,z⟩
    ⟨z,z,z,z,z,m,p,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,p,z,z,z,z,p,z,z,m,z,z,z⟩
    ⟨z,p,m,z,z,m,p,z,z,z,z,z,z⟩
    ⟨m,z,p,m,z,z,p,z,m,m,p,p,z⟩)
    (pick g
    ⟨z,z,z,z,z,m,p,p,z,m,z,z,z⟩
    ⟨m,p,z,m,z,z,p,z,z,m,z,p,z⟩
    ⟨z,p,m,m,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,p,m,p,z,z,m,z,z,z,z,m,z⟩
    ⟨z,z,m,z,p,p,z,z,m,z,z,z,z⟩
    ⟨m,p,m,p,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,z,z,p,m,z,z,m,z,z,z⟩
    ⟨p,p,m,z,z,z,m,z,z,z,z,z,z⟩
    ⟨z,z,m,p,z,m,z,p,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,z,z,z,z,m,p,z,m,z,z,z⟩
    ⟨z,p,z,p,m,m,m,p,z,z,z,z,z⟩
    ⟨p,p,m,m,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,m,p,z,z,z,z,z,z,z,m,z⟩
    ⟨m,z,m,z,p,p,p,z,m,z,z,z,z⟩
    ⟨z,z,z,z,z,z,z,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,p,z,z,z,p,z,z,z,m,z,z,z⟩
    ⟨z,p,m,z,z,z,z,z,z,z,z,z,z⟩
    ⟨m,z,m,p,z,m,p,p,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,z,p,z,m,z,z,z⟩
    ⟨p,z,m,z,z,m,z,p,z,z,z,z,z⟩
    ⟨z,p,m,m,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,p,m,p,z,z,p,z,z,z,z,m,z⟩
    ⟨z,p,z,p,m,m,z,z,z,z,p,m,z⟩
    ⟨p,p,m,m,z,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,m,p,p,p,z,z,m,z,z,z⟩
    ⟨m,p,m,z,z,z,p,z,z,z,z,z,z⟩
    ⟨z,p,z,z,m,m,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,z,z,z,p,p,z,m,z,z,z⟩
    ⟨z,z,m,z,z,m,p,p,z,z,z,z,z⟩
    ⟨m,p,m,m,z,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,p,m,p,z,p,m,z,z,z,z,m,z⟩
    ⟨m,z,m,z,p,z,p,p,m,p,z,z,m⟩
    ⟨z,z,z,z,z,p,m,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,p,z,z,z,z,z,p,z,z,z,z,m⟩
    ⟨z,p,m,z,z,p,m,z,z,z,z,z,z⟩
    ⟨m,z,m,p,z,z,z,p,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,p,m,p,z,m,z,z,z⟩
    ⟨p,z,m,z,z,z,m,p,z,z,z,z,z⟩
    ⟨z,p,m,p,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,p,m,p,z,p,z,z,z,z,z,m,z⟩
    ⟨z,p,z,m,z,z,z,z,z,z,p,z,m⟩
    ⟨m,z,z,z,z,p,z,z,m,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,p,z,z,z,p,z,z,z,m,z⟩
    ⟨m,p,m,z,z,p,z,z,z,z,z,z,z⟩
    ⟨z,p,z,z,m,z,m,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,z,z,p,z,p,z,m,z,z,z⟩
    ⟨z,z,m,z,z,z,z,p,z,z,z,z,z⟩
    ⟨m,p,m,p,m,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,z,z,p,z,z,z,m,p,m,z⟩
    ⟨p,z,m,z,z,z,z,z,z,z,p,m,z⟩
    ⟨z,p,m,m,z,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,m,p,z,z,p,p,z,z,z,m,z⟩
    ⟨z,z,z,m,z,p,z,z,z,m,p,z,z⟩
    ⟨p,z,m,m,z,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,m,m,p,p,p,p,z,m,z,z,z⟩
    ⟨m,z,m,z,z,z,p,p,z,z,z,z,z⟩
    ⟨z,z,z,z,m,m,z,p,z,z,p,z,z⟩))))
theorem case_pmz_ok : ∀ d e f g, valid p m z d e f g (case_pmz d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid p m z d e f g (case_pmz d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_pmp (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,p,m,z,p,m,z,z,z,z,z,z,m⟩
    ⟨z,z,m,p,p,z,z,z,m,z,z,z,z⟩
    ⟨p,z,z,p,z,m,m,z,m,z,p,z,z⟩)
    (pick g
    ⟨z,p,z,p,z,z,m,z,z,m,z,z,z⟩
    ⟨p,p,m,p,z,m,m,z,z,z,z,z,z⟩
    ⟨z,z,m,z,p,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,z,z,p,z,m,m,p,z,m,z,z,z⟩
    ⟨z,p,z,z,z,z,m,z,z,m,z,p,z⟩
    ⟨p,p,m,z,z,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,m,z,p,p,z,m,z,m,z,z,z⟩
    ⟨m,z,m,p,p,z,p,z,m,z,z,z,z⟩
    ⟨z,z,z,p,z,m,z,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,p,z,p,z,z,z,z,z,m,z,z,z⟩
    ⟨z,p,m,p,z,m,z,z,z,z,z,z,z⟩
    ⟨m,z,m,z,p,z,p,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,z,z,p,z,m,z,p,z,m,z,z,z⟩
    ⟨m,p,z,z,z,z,z,z,z,m,z,p,z⟩
    ⟨z,p,m,z,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,p,m,z,p,p,p,m,z,m,z,z,z⟩
    ⟨z,p,z,z,z,z,z,m,z,m,p,z,z⟩
    ⟨p,p,m,z,z,m,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,z,p,z,p,z,z,m,z,z,z⟩
    ⟨m,p,m,p,z,m,p,z,z,z,z,z,z⟩
    ⟨z,p,z,m,z,z,z,m,z,m,p,p,z⟩)
    (pick g
    ⟨m,z,z,p,z,m,p,p,z,m,z,z,z⟩
    ⟨z,z,m,m,p,z,p,z,z,m,z,p,z⟩
    ⟨m,p,m,z,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,p,m,z,p,z,z,z,z,z,z,z,m⟩
    ⟨m,z,m,p,p,p,z,z,m,z,z,z,z⟩
    ⟨z,z,z,p,z,z,m,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,p,z,p,z,p,m,z,z,m,z,z,z⟩
    ⟨z,p,m,p,z,z,m,z,z,z,z,z,z⟩
    ⟨p,m,z,p,z,m,m,p,m,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,p,z,z,m,p,z,m,z,z,z⟩
    ⟨p,z,m,p,z,m,m,p,z,z,z,z,z⟩
    ⟨z,p,m,z,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,p,m,z,p,z,p,z,z,z,z,z,m⟩
    ⟨z,p,z,z,z,m,z,z,z,z,p,z,m⟩
    ⟨p,p,m,z,z,z,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,z,p,p,z,z,z,m,z,z,z⟩
    ⟨m,p,m,p,z,z,z,z,z,z,z,z,z⟩
    ⟨z,p,z,p,m,m,m,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,p,z,z,z,p,z,m,z,z,z⟩
    ⟨z,z,m,p,z,m,z,p,z,z,z,z,z⟩
    ⟨m,p,m,z,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,z,z,z,z,z,m,p,m,z⟩
    ⟨p,z,m,p,z,m,z,z,z,z,p,m,z⟩
    ⟨z,p,m,z,z,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,m,z,p,p,p,z,z,m,z,z,z⟩
    ⟨z,z,z,z,z,z,z,z,z,m,p,z,z⟩
    ⟨p,z,m,z,z,m,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,m,z,p,z,p,p,z,m,z,z,z⟩
    ⟨m,z,m,p,z,m,p,p,z,z,z,z,z⟩
    ⟨z,z,z,m,z,z,z,z,z,m,p,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,p,m,z,p,p,z,z,z,z,z,z,m⟩
    ⟨z,p,z,z,z,z,m,z,z,z,p,z,m⟩
    ⟨m,z,z,p,z,p,m,z,m,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,z,p,z,z,p,z,z,z,z,m⟩
    ⟨m,p,m,p,z,p,m,z,z,z,z,z,z⟩
    ⟨z,m,z,p,z,z,m,p,m,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,p,z,p,m,p,z,m,z,z,z⟩
    ⟨z,z,m,p,z,z,m,p,z,z,z,z,z⟩
    ⟨m,p,m,z,z,p,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,z,p,m,z,z,m,p,m,z⟩
    ⟨m,p,z,z,z,z,z,z,z,z,p,z,m⟩
    ⟨z,p,m,z,z,p,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,m,z,p,z,p,p,z,z,z,z,m⟩
    ⟨z,z,z,z,z,p,m,z,z,m,p,z,z⟩
    ⟨p,z,m,z,z,z,m,z,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,m,z,p,p,z,p,z,m,z,z,z⟩
    ⟨m,z,m,p,z,z,z,p,z,z,z,z,z⟩
    ⟨z,z,z,p,m,m,m,p,z,z,p,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,p,z,p,z,z,z,m,p,m,z⟩
    ⟨z,z,m,p,z,z,z,z,z,z,p,m,z⟩
    ⟨m,p,m,z,z,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,z,p,z,z,z,p,z,m,p,m,z⟩
    ⟨m,z,z,z,z,p,z,z,z,m,p,z,z⟩
    ⟨z,z,m,z,z,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,m,z,p,p,p,p,z,m,z,z,z⟩
    ⟨z,m,z,z,z,z,z,p,z,m,p,z,z⟩
    ⟨p,m,m,z,z,m,z,p,z,z,p,z,z⟩))))
theorem case_pmp_ok : ∀ d e f g, valid p m p d e f g (case_pmp d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid p m p d e f g (case_pmp d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_pzm (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,z,p,m,p,p,z,z,m,m,z,z,z⟩
    ⟨m,p,p,z,z,z,z,z,m,z,z,z,z⟩
    ⟨z,p,z,z,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,p,p,m,z,z,m,z,z,m,z,z,z⟩
    ⟨z,z,p,z,z,m,z,p,m,z,z,z,z⟩
    ⟨m,p,p,m,z,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,p,z,z,z,m,z,p,z,z,m,z,z⟩
    ⟨m,z,z,m,p,z,p,p,m,z,m,p,z⟩
    ⟨z,z,p,m,z,m,z,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,p,z,z,z,m,z,z,z,z,z,m,z⟩
    ⟨z,z,z,m,p,z,p,z,m,z,z,z,z⟩
    ⟨m,p,z,z,z,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,p,m,z,z,z,z,z,m,z,z,z⟩
    ⟨p,p,z,m,z,m,z,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,z,z,m,z,z,z,p⟩)
    (pick g
    ⟨p,z,p,m,z,m,z,p,z,m,z,z,z⟩
    ⟨z,p,m,z,z,z,z,z,z,z,m,z,p⟩
    ⟨m,z,p,m,z,m,p,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,z,z,z,m,p,z,z,z,z,m,z⟩
    ⟨p,p,m,z,z,z,z,m,z,z,z,m,p⟩
    ⟨z,z,p,m,z,m,p,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,p,p,m,z,z,p,z,z,m,z,z,z⟩
    ⟨z,p,z,m,z,m,p,z,z,z,z,z,z⟩
    ⟨p,p,m,m,z,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨z,z,p,m,z,m,p,p,z,m,z,z,z⟩
    ⟨p,z,z,m,z,z,z,z,z,m,z,z,p⟩
    ⟨z,p,z,z,m,m,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨p,p,z,z,z,z,m,z,z,z,z,m,z⟩
    ⟨z,z,z,m,p,p,z,z,m,z,z,z,z⟩
    ⟨m,p,z,z,z,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,p,m,z,p,m,z,z,m,z,z,z⟩
    ⟨p,p,z,m,z,z,m,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,m,z,p,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,z,z,z,z,z,p,z,z,m,z,z⟩
    ⟨z,p,p,z,m,m,m,p,z,z,z,z,z⟩
    ⟨m,z,p,m,z,z,z,p,m,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,z,z,z,z,z,z,z,z,z,m,z⟩
    ⟨m,z,z,m,p,p,p,z,m,z,z,z,z⟩
    ⟨z,z,m,m,p,z,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,p,m,z,p,z,z,z,m,z,z,z⟩
    ⟨z,p,z,m,z,z,z,z,z,z,z,z,z⟩
    ⟨p,p,m,m,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,z,z,z,p,z,m,z,z,z⟩
    ⟨p,z,z,m,z,m,z,p,z,z,z,z,z⟩
    ⟨z,p,z,z,m,z,m,z,z,z,z,z,p⟩))
    (pick f
    (pick g
    ⟨m,p,z,z,z,z,p,z,z,z,z,m,z⟩
    ⟨z,p,m,z,z,m,p,z,z,p,z,m,z⟩
    ⟨m,z,p,m,z,z,p,z,m,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,m,p,p,z,z,z,m,z⟩
    ⟨m,p,z,m,z,z,p,z,z,z,z,z,z⟩
    ⟨z,p,m,m,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,m,z,z,p,p,z,m,z,z,z⟩
    ⟨z,z,z,m,z,m,p,p,z,z,z,z,z⟩
    ⟨p,z,m,m,z,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,p,z,z,z,p,m,z,z,z,z,m,z⟩
    ⟨p,p,m,z,z,z,m,z,z,p,z,m,z⟩
    ⟨z,z,m,m,p,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨p,z,z,z,z,z,m,p,z,z,z,m,z⟩
    ⟨z,p,z,m,z,p,m,z,z,z,z,z,z⟩
    ⟨p,p,m,m,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,z,p,m,p,z,m,z,z,z⟩
    ⟨p,z,z,m,z,z,m,p,z,z,z,z,z⟩
    ⟨z,p,z,z,m,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,p,z,z,z,p,z,z,z,z,z,m,z⟩
    ⟨z,p,m,z,z,z,z,z,z,p,z,m,z⟩
    ⟨m,z,m,m,p,p,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,z,z,p,z,z,z,m,z⟩
    ⟨m,p,z,m,z,p,z,z,z,z,z,z,z⟩
    ⟨z,p,m,m,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,m,z,p,z,p,z,m,z,z,z⟩
    ⟨z,z,z,m,z,z,z,p,z,z,z,z,z⟩
    ⟨p,z,m,m,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,m,p,p,p,z,z,z,z,m,z⟩
    ⟨m,p,m,z,z,z,p,z,z,p,z,m,z⟩
    ⟨z,p,z,z,m,m,z,z,z,p,p,m,z⟩)
    (pick g
    ⟨m,z,z,z,z,z,p,p,z,z,z,m,z⟩
    ⟨z,z,m,z,z,m,p,p,z,p,z,m,z⟩
    ⟨m,p,m,m,z,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,z,m,m,z,p,p,z,z,m,z⟩
    ⟨m,z,z,m,z,z,p,p,z,z,z,z,z⟩
    ⟨z,z,m,m,z,m,p,p,z,p,z,z,z⟩))))
theorem case_pzm_ok : ∀ d e f g, valid p z m d e f g (case_pzm d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid p z m d e f g (case_pzm d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_pzz (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,p,z,p,z,m,m,z,z,z,z,m,z⟩
    ⟨z,z,z,z,p,z,z,z,m,z,z,z,z⟩
    ⟨m,p,z,p,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,p,z,z,z,m,z,z,m,z,z,z⟩
    ⟨p,p,z,z,z,m,m,z,z,z,z,z,z⟩
    ⟨z,z,z,m,p,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨p,z,p,z,z,m,m,p,z,m,z,z,z⟩
    ⟨z,p,p,m,z,z,m,z,z,m,z,p,z⟩
    ⟨p,p,z,m,z,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,z,p,z,m,z,z,z,z,z,m,z⟩
    ⟨p,p,m,m,p,z,z,m,z,z,z,z,z⟩
    ⟨z,z,m,z,p,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,p,z,z,z,z,z,z,m,z,z,z⟩
    ⟨z,p,z,z,z,m,z,z,z,z,z,z,z⟩
    ⟨m,z,z,m,p,z,p,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,z,p,z,z,m,z,p,z,m,z,z,z⟩
    ⟨m,p,p,m,z,z,z,z,z,m,z,p,z⟩
    ⟨z,p,z,m,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,p,z,p,z,m,p,z,z,z,z,m,z⟩
    ⟨z,p,m,m,p,z,p,m,z,z,z,z,z⟩
    ⟨p,p,z,m,z,m,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,z,m,p,z,p,z,z,m,z,z,z⟩
    ⟨m,p,z,z,z,m,p,z,z,z,z,z,z⟩
    ⟨z,p,m,z,z,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨m,z,p,z,z,m,p,p,z,m,z,z,z⟩
    ⟨z,z,z,z,z,z,z,z,z,m,z,z,p⟩
    ⟨m,p,z,m,z,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,p,z,p,z,z,m,z,z,z,z,m,z⟩
    ⟨m,z,z,z,p,p,z,z,m,z,z,z,z⟩
    ⟨z,z,m,z,p,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,p,z,z,p,m,z,z,m,z,z,z⟩
    ⟨z,p,z,z,z,z,m,z,z,z,z,z,z⟩
    ⟨p,p,m,z,z,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,z,m,p,z,m,z,z,z⟩
    ⟨p,z,z,z,z,m,m,p,z,z,z,z,z⟩
    ⟨z,p,z,m,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,p,z,p,z,z,z,z,z,z,z,m,z⟩
    ⟨z,p,m,m,p,p,z,m,z,z,z,z,z⟩
    ⟨m,z,m,z,p,z,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,p,p,z,z,z,m,z,z,z⟩
    ⟨m,p,z,z,z,z,z,z,z,z,z,z,z⟩
    ⟨z,p,m,z,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,z,z,p,z,m,z,z,z⟩
    ⟨z,z,z,z,z,m,z,p,z,z,z,z,z⟩
    ⟨m,p,z,m,z,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,z,p,z,p,z,z,z,z,m,z⟩
    ⟨m,p,m,m,p,p,p,m,z,z,z,z,z⟩
    ⟨z,p,z,m,z,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,m,p,p,p,z,z,m,z,z,z⟩
    ⟨z,z,m,m,p,z,p,z,z,z,z,z,z⟩
    ⟨m,p,m,z,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,m,p,z,p,p,z,m,z,z,z⟩
    ⟨m,z,z,z,z,m,p,p,z,z,z,z,z⟩
    ⟨z,z,m,z,z,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,p,z,p,z,p,m,z,z,z,z,m,z⟩
    ⟨z,p,m,p,z,z,m,z,z,p,z,m,z⟩
    ⟨m,z,m,z,p,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,p,z,z,m,p,z,z,z,m,z⟩
    ⟨m,p,z,z,z,p,m,z,z,z,z,z,z⟩
    ⟨z,p,m,z,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,z,p,m,p,z,m,z,z,z⟩
    ⟨z,z,z,z,z,z,m,p,z,z,z,z,z⟩
    ⟨p,z,m,z,z,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,z,p,p,z,z,z,z,z,m,z⟩
    ⟨m,p,m,p,z,z,z,z,z,p,z,m,z⟩
    ⟨z,p,z,m,z,p,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,p,z,z,z,p,z,z,z,m,z⟩
    ⟨z,z,m,m,p,p,z,z,z,z,z,z,z⟩
    ⟨m,p,m,z,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,m,p,p,z,p,z,m,z,z,z⟩
    ⟨m,z,z,z,z,z,z,p,z,z,z,z,z⟩
    ⟨z,z,m,z,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,m,z,p,p,p,z,z,z,z,m,z⟩
    ⟨z,z,z,z,z,z,z,z,z,z,p,m,z⟩
    ⟨m,p,z,m,z,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,m,z,p,z,p,p,z,z,z,m,z⟩
    ⟨m,z,m,m,p,p,p,z,z,z,z,z,z⟩
    ⟨z,z,z,m,z,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,m,p,p,p,p,z,m,z,z,z⟩
    ⟨z,m,m,m,p,z,p,p,z,z,z,z,z⟩
    ⟨m,z,m,z,z,m,p,p,z,p,z,z,z⟩))))
theorem case_pzz_ok : ∀ d e f g, valid p z z d e f g (case_pzz d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid p z z d e f g (case_pzz d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_pzp (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,p,z,z,p,m,z,z,z,z,z,z,m⟩
    ⟨p,p,m,z,p,z,m,m,z,z,z,z,z⟩
    ⟨z,z,m,p,p,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,p,p,z,z,m,z,z,m,z,z,z⟩
    ⟨z,p,z,p,z,m,m,z,z,z,z,z,z⟩
    ⟨m,z,z,z,p,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,z,p,p,z,m,m,p,z,m,z,z,z⟩
    ⟨m,p,p,z,z,z,m,z,z,m,z,p,z⟩
    ⟨z,p,z,z,z,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨p,z,m,p,p,m,z,z,z,z,z,m,z⟩
    ⟨z,p,m,z,p,z,z,m,z,z,z,z,z⟩
    ⟨m,z,m,p,p,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,p,z,z,z,z,m,z,z,z⟩
    ⟨m,p,z,p,z,m,z,z,z,z,z,z,z⟩
    ⟨z,p,m,m,p,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨m,z,p,p,z,m,z,p,z,m,z,z,z⟩
    ⟨z,z,z,m,p,z,z,z,z,m,z,p,z⟩
    ⟨m,p,z,z,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,p,p,m,p,z,z,z,z,m,z⟩
    ⟨m,p,m,z,p,z,p,m,z,z,z,z,z⟩
    ⟨z,p,z,z,z,m,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,z,p,z,p,z,z,m,z,z,z⟩
    ⟨z,z,m,z,p,m,p,z,z,z,z,z,z⟩
    ⟨m,p,m,m,p,z,p,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,z,z,p,m,p,p,z,m,z,z,z⟩
    ⟨m,z,z,m,p,z,p,z,z,m,z,p,z⟩
    ⟨z,z,m,m,p,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,p,z,z,p,z,z,z,z,z,z,z,m⟩
    ⟨z,p,m,z,p,p,m,m,z,z,z,z,z⟩
    ⟨m,z,m,p,p,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,p,p,m,z,z,m,z,z,z⟩
    ⟨m,p,z,p,z,z,m,z,z,z,z,z,z⟩
    ⟨z,p,m,p,z,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,p,z,z,m,p,z,m,z,z,z⟩
    ⟨z,z,z,p,z,m,m,p,z,z,z,z,z⟩
    ⟨m,p,z,z,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,m,p,p,z,z,z,z,z,z,m,z⟩
    ⟨m,p,m,z,p,p,z,m,z,z,z,z,z⟩
    ⟨z,p,z,z,z,z,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,z,p,p,z,z,z,m,z,z,z⟩
    ⟨z,z,m,z,p,z,z,z,z,z,z,z,z⟩
    ⟨m,p,m,p,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,z,z,p,z,m,z,z,z⟩
    ⟨m,z,z,p,z,m,z,p,z,z,z,z,z⟩
    ⟨z,z,m,m,p,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,m,p,p,z,p,z,z,z,z,m,z⟩
    ⟨z,z,z,p,z,m,z,z,z,z,p,m,z⟩
    ⟨m,p,z,z,z,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,m,p,p,m,p,p,z,z,z,m,z⟩
    ⟨m,z,m,z,p,z,p,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,m,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,z,p,z,p,p,z,m,z,z,z⟩
    ⟨z,m,m,z,p,m,p,p,z,z,z,z,z⟩
    ⟨m,z,m,m,p,z,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,m,p,p,p,m,z,z,z,z,m,z⟩
    ⟨m,p,m,z,p,z,z,z,z,p,z,z,m⟩
    ⟨z,m,z,z,p,p,m,z,m,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,z,p,z,z,p,z,z,z,z,m⟩
    ⟨z,z,m,z,p,p,m,z,z,z,z,z,z⟩
    ⟨m,p,m,p,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,p,m,p,z,m,z,z,z⟩
    ⟨m,z,z,p,z,z,m,p,z,z,z,z,z⟩
    ⟨z,z,m,p,z,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,m,p,p,p,z,z,z,z,z,m,z⟩
    ⟨z,z,z,p,z,z,m,z,z,z,p,m,z⟩
    ⟨m,p,z,z,z,p,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,m,m,p,p,z,z,p,z,z,z,m,z⟩
    ⟨m,z,m,z,p,p,z,z,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,m,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,z,p,p,z,p,z,m,z,z,z⟩
    ⟨z,m,m,z,p,z,z,p,z,z,z,z,z⟩
    ⟨m,z,m,p,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,m,z,z,p,p,z,z,z,m,p,m,z⟩
    ⟨m,z,z,p,z,z,z,z,z,z,p,m,z⟩
    ⟨z,z,m,m,p,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,m,p,p,z,p,p,z,z,z,m,z⟩
    ⟨z,m,z,m,p,p,z,z,z,m,p,z,z⟩
    ⟨m,z,z,z,z,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,m,p,p,z,z,p,m,z,z,z⟩
    ⟨m,m,m,z,p,z,p,p,z,z,z,z,z⟩
    ⟨z,m,z,z,z,m,z,p,z,z,p,z,z⟩))))
theorem case_pzp_ok : ∀ d e f g, valid p z p d e f g (case_pzp d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid p z p d e f g (case_pzp d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_ppm (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨p,p,p,z,z,m,m,z,z,z,z,m,z⟩
    ⟨z,z,p,m,p,z,z,z,m,z,z,z,z⟩
    ⟨m,p,p,z,z,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,m,p,z,z,z,z,z,m,z,z⟩
    ⟨p,p,p,m,z,m,m,z,z,z,z,z,z⟩
    ⟨z,z,p,z,z,z,m,z,m,z,z,z,p⟩)
    (pick g
    ⟨m,p,p,z,z,m,z,p,z,z,m,z,z⟩
    ⟨z,p,z,z,z,z,m,z,z,z,m,z,p⟩
    ⟨m,z,z,m,p,m,p,p,m,p,m,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,p,z,z,m,z,z,z,z,z,m,z⟩
    ⟨m,z,p,m,p,z,p,z,m,z,z,z,z⟩
    ⟨z,z,z,m,p,m,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,z,m,p,z,p,z,z,z,m,z,z⟩
    ⟨z,p,p,m,z,m,z,z,z,z,z,z,z⟩
    ⟨p,p,z,m,z,z,m,m,z,z,z,z,p⟩)
    (pick g
    ⟨z,z,z,m,p,m,p,p,z,z,m,z,z⟩
    ⟨m,p,z,z,z,z,z,z,z,z,m,z,p⟩
    ⟨z,p,p,z,m,m,m,z,z,z,z,z,p⟩))
    (pick f
    (pick g
    ⟨m,p,p,z,z,m,p,z,z,z,z,m,z⟩
    ⟨z,p,z,z,z,z,z,m,z,z,z,m,p⟩
    ⟨m,z,z,m,p,p,p,m,m,z,z,z,p⟩)
    (pick g
    ⟨z,z,p,z,z,z,z,z,z,m,z,m,p⟩
    ⟨m,p,p,m,z,m,p,z,z,z,z,z,z⟩
    ⟨z,p,z,m,z,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨m,z,z,m,p,p,p,z,z,m,m,z,p⟩
    ⟨z,z,p,m,z,z,z,z,z,m,z,z,p⟩
    ⟨p,z,z,m,z,m,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,p,p,z,z,z,m,z,z,z,z,m,z⟩
    ⟨m,z,p,m,p,p,z,z,m,z,z,z,z⟩
    ⟨z,z,z,m,p,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,z,m,p,p,z,z,z,z,m,z,z⟩
    ⟨z,p,p,m,z,z,m,z,z,z,z,z,z⟩
    ⟨p,p,z,m,z,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,p,z,z,p,z,z,m,z,z⟩
    ⟨p,z,p,m,z,m,m,p,z,z,z,z,z⟩
    ⟨z,m,p,z,z,z,m,p,m,z,z,z,p⟩))
    (pick f
    (pick g
    ⟨m,p,p,z,z,z,z,z,z,z,z,m,z⟩
    ⟨z,p,z,z,z,m,z,z,z,p,z,m,z⟩
    ⟨m,z,z,m,p,z,p,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,m,z,p,z,z,z,m,z⟩
    ⟨m,p,p,m,z,z,z,z,z,z,z,z,z⟩
    ⟨z,p,z,m,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,z,m,p,z,p,p,z,z,m,z,z⟩
    ⟨z,z,p,m,z,m,z,p,z,z,z,z,z⟩
    ⟨p,z,z,m,z,z,m,z,z,z,z,z,p⟩))
    (pick f
    (pick g
    ⟨z,z,z,m,p,z,p,z,z,z,z,m,z⟩
    ⟨m,p,z,z,z,m,p,z,z,p,z,m,z⟩
    ⟨z,p,m,z,z,z,z,m,z,p,z,m,p⟩)
    (pick g
    ⟨m,z,p,z,z,m,p,p,z,z,z,m,z⟩
    ⟨z,z,z,z,z,z,z,z,z,z,z,m,p⟩
    ⟨m,p,z,m,z,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,z,z,z,p,z,m,z,m,p⟩
    ⟨m,z,p,m,z,m,p,p,z,z,z,z,z⟩
    ⟨z,z,z,m,z,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,p,p,z,z,p,m,z,z,z,z,m,z⟩
    ⟨z,p,z,z,z,z,m,z,z,p,z,m,z⟩
    ⟨m,z,z,m,p,p,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,z,z,m,p,z,z,z,m,z⟩
    ⟨m,p,p,m,z,p,m,z,z,z,z,z,z⟩
    ⟨z,p,z,m,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,z,m,p,p,z,p,z,z,m,z,z⟩
    ⟨z,z,p,m,z,z,m,p,z,z,z,z,z⟩
    ⟨p,z,z,m,z,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,m,p,p,z,z,z,z,z,m,z⟩
    ⟨m,p,z,z,z,z,z,z,z,p,z,m,z⟩
    ⟨z,p,p,z,m,m,m,z,z,p,p,m,z⟩)
    (pick g
    ⟨m,z,p,z,z,z,z,p,z,z,z,m,z⟩
    ⟨z,z,z,z,z,m,z,p,z,p,z,m,z⟩
    ⟨m,p,z,m,z,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,p,p,z,m,m,m,p,p,z,z,m,z⟩
    ⟨m,z,p,m,z,z,z,p,z,z,z,z,z⟩
    ⟨z,z,z,m,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,m,p,p,p,z,z,z,z,m,z⟩
    ⟨z,z,m,m,p,z,p,z,z,p,z,m,z⟩
    ⟨p,z,z,m,z,m,z,z,z,p,p,m,z⟩)
    (pick g
    ⟨z,m,z,m,p,z,p,p,z,z,z,m,z⟩
    ⟨m,z,z,z,z,m,p,p,z,p,z,m,z⟩
    ⟨z,z,m,z,z,z,z,z,z,p,z,m,p⟩)
    (pick g
    ⟨p,z,z,m,z,m,z,p,p,z,z,m,z⟩
    ⟨z,m,z,z,z,z,z,p,z,z,z,m,p⟩
    ⟨m,z,z,m,z,m,p,p,z,p,z,z,z⟩))))
theorem case_ppm_ok : ∀ d e f g, valid p p m d e f g (case_ppm d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid p p m d e f g (case_ppm d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_ppz (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨z,p,p,p,z,m,m,z,z,z,z,m,z⟩
    ⟨p,p,z,m,p,z,m,m,z,z,z,z,z⟩
    ⟨z,z,z,z,p,m,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨m,p,z,z,p,z,z,z,z,z,m,z,z⟩
    ⟨z,p,p,z,z,m,m,z,z,z,z,z,z⟩
    ⟨m,z,p,m,p,z,z,z,m,z,z,p,z⟩)
    (pick g
    ⟨z,z,z,z,p,m,z,p,z,z,m,z,z⟩
    ⟨m,p,z,m,p,z,z,z,z,z,m,p,z⟩
    ⟨z,p,p,m,z,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,p,p,p,z,m,z,z,z,z,z,m,z⟩
    ⟨z,p,z,m,p,z,z,m,z,z,z,z,z⟩
    ⟨p,p,m,m,p,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,p,z,z,z,z,m,z,z,z⟩
    ⟨m,p,p,z,z,m,z,z,z,z,z,z,z⟩
    ⟨z,p,z,z,z,z,m,m,z,z,z,z,p⟩)
    (pick g
    ⟨p,m,p,m,p,m,z,p,z,m,z,z,z⟩
    ⟨z,z,p,z,z,z,m,z,z,m,z,z,p⟩
    ⟨m,p,p,m,z,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,z,p,m,p,z,z,z,z,m,z⟩
    ⟨m,p,z,m,p,z,p,m,z,z,z,z,z⟩
    ⟨z,p,m,m,p,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,m,p,z,p,z,z,m,z,z,z⟩
    ⟨z,z,z,m,p,m,p,z,z,z,z,z,z⟩
    ⟨m,p,z,z,z,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨z,m,p,m,p,m,p,p,z,m,z,z,z⟩
    ⟨m,z,p,z,z,z,z,z,z,m,z,z,p⟩
    ⟨z,z,z,z,z,m,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,p,p,p,z,z,m,z,z,z,z,m,z⟩
    ⟨z,p,z,m,p,p,m,m,z,z,z,z,z⟩
    ⟨m,z,z,z,p,z,z,z,m,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,m,p,p,m,z,z,m,z,z,z⟩
    ⟨m,p,p,z,z,z,m,z,z,z,z,z,z⟩
    ⟨z,p,z,z,z,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,z,z,p,z,z,p,z,z,m,z,z⟩
    ⟨z,z,p,z,z,m,m,p,z,z,z,z,z⟩
    ⟨m,p,p,m,z,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,z,p,z,z,z,z,z,z,m,z⟩
    ⟨m,p,z,m,p,p,z,m,z,z,z,z,z⟩
    ⟨z,p,m,m,p,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,m,p,p,z,z,z,m,z,z,z⟩
    ⟨z,z,z,m,p,z,z,z,z,z,z,z,z⟩
    ⟨m,p,z,z,z,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,m,p,z,z,p,z,m,z,z,z⟩
    ⟨m,z,p,z,z,m,z,p,z,z,z,z,z⟩
    ⟨z,z,z,z,z,z,m,z,z,z,z,z,p⟩))
    (pick f
    (pick g
    ⟨m,z,z,z,p,z,p,z,z,z,z,m,z⟩
    ⟨z,z,m,z,p,m,p,z,z,p,z,m,z⟩
    ⟨m,p,m,m,p,z,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,m,p,p,z,z,z,m,z⟩
    ⟨m,z,z,m,p,z,p,z,z,z,z,z,z⟩
    ⟨z,z,m,m,p,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,m,p,z,p,p,z,m,z,z,z⟩
    ⟨z,m,z,m,p,m,p,p,z,z,z,z,z⟩
    ⟨m,z,z,z,z,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,z,p,p,m,z,z,z,z,m,z⟩
    ⟨m,p,z,p,z,z,m,z,z,p,z,m,z⟩
    ⟨z,p,m,m,p,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,p,z,z,m,p,z,z,z,m,z⟩
    ⟨z,z,z,m,p,p,m,z,z,z,z,z,z⟩
    ⟨m,p,z,z,z,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,m,p,p,m,p,z,m,z,z,z⟩
    ⟨m,z,p,z,z,z,m,p,z,z,z,z,z⟩
    ⟨z,z,z,z,z,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,z,p,p,z,z,z,z,z,m,z⟩
    ⟨z,z,m,z,p,z,z,z,z,p,z,m,z⟩
    ⟨m,p,m,m,p,p,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,z,p,z,z,p,z,z,z,m,z⟩
    ⟨m,z,z,m,p,p,z,z,z,z,z,z,z⟩
    ⟨z,z,m,m,p,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,m,p,p,z,p,z,m,z,z,z⟩
    ⟨z,m,z,m,p,z,z,p,z,z,z,z,z⟩
    ⟨m,z,z,z,z,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,p,m,m,p,p,z,m,p,z,z,m,z⟩
    ⟨m,z,m,z,p,z,p,z,z,p,z,m,z⟩
    ⟨z,z,z,z,z,m,z,z,z,p,p,m,z⟩)
    (pick g
    ⟨m,m,z,z,p,z,p,p,z,z,z,m,z⟩
    ⟨z,m,m,z,p,m,p,p,z,p,z,m,z⟩
    ⟨m,z,m,m,p,z,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,z,z,m,z,p,p,z,z,m,z⟩
    ⟨m,m,z,m,p,z,p,p,z,z,z,z,z⟩
    ⟨z,m,m,m,p,m,p,p,z,p,z,z,z⟩))))
theorem case_ppz_ok : ∀ d e f g, valid p p z d e f g (case_ppz d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid p p z d e f g (case_ppz d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def case_ppp (d e f g : T) : Coeff :=
  (pick d
    (pick e
    (pick f
    (pick g
    ⟨m,p,p,z,p,m,z,z,z,z,z,z,m⟩
    ⟨z,p,z,z,p,z,m,m,z,z,z,z,z⟩
    ⟨p,p,m,z,p,m,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,p,z,p,z,m,z,z,m,z,z,z⟩
    ⟨m,p,p,p,z,m,m,z,z,z,z,z,z⟩
    ⟨z,p,z,m,p,z,m,m,z,z,z,p,z⟩)
    (pick g
    ⟨p,m,p,z,p,m,m,p,z,m,z,z,z⟩
    ⟨z,z,p,m,p,z,m,z,z,m,z,p,z⟩
    ⟨m,p,p,z,z,m,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,z,z,p,p,m,z,z,z,z,z,m,z⟩
    ⟨m,p,z,z,p,z,z,m,z,z,z,z,z⟩
    ⟨z,p,m,z,p,m,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,p,z,z,z,z,m,z,z,z⟩
    ⟨z,z,z,z,p,m,z,z,z,z,z,z,z⟩
    ⟨m,p,z,m,p,z,z,m,z,z,z,p,z⟩)
    (pick g
    ⟨z,m,p,z,p,m,z,p,z,m,z,z,z⟩
    ⟨m,z,p,m,p,z,z,z,z,m,z,p,z⟩
    ⟨z,z,z,m,p,m,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,p,p,m,p,z,z,z,z,m,z⟩
    ⟨z,z,p,m,p,z,z,m,z,m,p,z,z⟩
    ⟨m,p,m,z,p,m,p,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,p,z,m,p,z,z,m,p,m,z,z,z⟩
    ⟨m,z,z,z,p,m,p,z,z,z,z,z,z⟩
    ⟨z,z,m,z,p,z,z,m,z,z,z,z,p⟩)
    (pick g
    ⟨m,m,p,z,p,m,p,p,z,m,z,z,z⟩
    ⟨z,m,z,z,p,z,z,z,z,m,z,z,p⟩
    ⟨m,z,z,m,p,m,p,z,z,z,z,p,z⟩)))
    (pick e
    (pick f
    (pick g
    ⟨z,z,z,p,p,z,m,z,z,z,z,m,z⟩
    ⟨m,p,z,z,p,p,m,m,z,z,z,z,z⟩
    ⟨z,p,m,z,p,z,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨m,z,p,z,p,p,m,z,z,m,z,z,z⟩
    ⟨z,z,z,z,p,z,m,z,z,z,z,z,z⟩
    ⟨m,p,z,p,z,m,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,p,z,p,z,m,p,z,m,z,z,z⟩
    ⟨m,z,p,p,z,m,m,p,z,z,z,z,z⟩
    ⟨z,z,z,m,p,z,m,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨m,z,z,p,p,z,z,z,z,z,z,m,z⟩
    ⟨z,z,m,p,p,m,z,z,z,p,z,m,z⟩
    ⟨m,p,m,z,p,z,z,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,p,p,m,z,p,z,z,z,m,z⟩
    ⟨m,z,z,z,p,z,z,z,z,z,z,z,z⟩
    ⟨z,z,m,z,p,m,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,p,z,z,p,z,m,z,z,z⟩
    ⟨z,m,z,z,p,m,z,p,z,z,z,z,z⟩
    ⟨m,z,z,m,p,z,z,z,z,z,z,p,z⟩))
    (pick f
    (pick g
    ⟨z,p,m,z,p,z,z,m,p,z,z,m,z⟩
    ⟨m,z,m,p,p,m,p,z,z,p,z,m,z⟩
    ⟨z,z,z,m,p,z,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,p,p,m,p,p,z,z,z,m,z⟩
    ⟨z,p,m,m,p,z,z,m,p,z,z,z,z⟩
    ⟨m,z,m,z,p,m,p,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,p,z,z,z,p,m,z,z,z⟩
    ⟨m,m,z,z,p,m,p,p,z,z,z,z,z⟩
    ⟨z,m,m,z,p,z,z,z,z,z,z,z,p⟩)))
    (pick e
    (pick f
    (pick g
    ⟨m,z,z,p,p,p,m,z,z,z,z,m,z⟩
    ⟨z,z,m,p,p,z,m,z,z,p,z,m,z⟩
    ⟨m,p,m,z,p,p,m,m,z,p,z,z,z⟩)
    (pick g
    ⟨z,m,z,p,p,z,m,p,z,z,z,m,z⟩
    ⟨m,z,z,z,p,p,m,z,z,z,z,z,z⟩
    ⟨z,z,m,z,p,z,m,z,z,p,z,z,z⟩)
    (pick g
    ⟨m,m,p,z,p,p,m,p,z,m,z,z,z⟩
    ⟨z,m,z,z,p,z,m,p,z,z,z,z,z⟩
    ⟨m,z,z,p,z,m,m,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨z,p,m,z,p,p,m,m,p,z,z,m,z⟩
    ⟨m,z,m,p,p,z,z,z,z,p,z,m,z⟩
    ⟨z,z,z,m,p,p,m,m,z,z,p,z,z⟩)
    (pick g
    ⟨m,m,z,p,p,z,z,p,z,z,z,m,z⟩
    ⟨z,p,m,m,p,p,m,m,p,z,z,z,z⟩
    ⟨m,z,m,z,p,z,z,z,z,p,z,z,z⟩)
    (pick g
    ⟨z,z,z,m,p,p,m,z,p,m,z,z,z⟩
    ⟨m,m,z,z,p,z,z,p,z,z,z,z,z⟩
    ⟨z,m,m,z,p,m,z,p,z,p,z,z,z⟩))
    (pick f
    (pick g
    ⟨m,p,m,z,p,p,z,m,p,z,z,m,z⟩
    ⟨z,m,z,z,p,z,z,z,z,z,p,m,z⟩
    ⟨m,z,z,m,p,p,z,m,z,z,p,z,z⟩)
    (pick g
    ⟨z,z,m,z,p,z,z,z,p,z,z,m,z⟩
    ⟨m,p,m,m,p,p,z,m,p,z,z,z,z⟩
    ⟨z,m,z,m,p,z,z,z,z,z,p,z,z⟩)
    (pick g
    ⟨m,z,z,m,p,p,z,z,p,m,z,z,z⟩
    ⟨z,z,m,m,p,z,z,z,p,z,z,z,z⟩
    ⟨m,m,m,z,p,m,p,p,z,p,z,z,z⟩))))
theorem case_ppp_ok : ∀ d e f g, valid p p p d e f g (case_ppp d e f g) = true := by
  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>
    valid p p p d e f g (case_ppp d e f g))))) = true := by decide +kernel
  exact fun d e f g => cover (cover (cover (cover h d) e) f) g
def table (a b c d e f g : T) : Coeff :=
  (pick a
    (pick b
    (pick c
    (case_mmm d e f g)
    (case_mmz d e f g)
    (case_mmp d e f g))
    (pick c
    (case_mzm d e f g)
    (case_mzz d e f g)
    (case_mzp d e f g))
    (pick c
    (case_mpm d e f g)
    (case_mpz d e f g)
    (case_mpp d e f g)))
    (pick b
    (pick c
    (case_zmm d e f g)
    (case_zmz d e f g)
    (case_zmp d e f g))
    (pick c
    (case_zzm d e f g)
    (case_zzz d e f g)
    (case_zzp d e f g))
    (pick c
    (case_zpm d e f g)
    (case_zpz d e f g)
    (case_zpp d e f g)))
    (pick b
    (pick c
    (case_pmm d e f g)
    (case_pmz d e f g)
    (case_pmp d e f g))
    (pick c
    (case_pzm d e f g)
    (case_pzz d e f g)
    (case_pzp d e f g))
    (pick c
    (case_ppm d e f g)
    (case_ppz d e f g)
    (case_ppp d e f g))))
theorem complete (a b c d e f g : T) : valid a b c d e f g (table a b c d e f g) = true := by
  cases a <;> cases b <;> cases c
  · exact case_mmm_ok d e f g
  · exact case_mmz_ok d e f g
  · exact case_mmp_ok d e f g
  · exact case_mzm_ok d e f g
  · exact case_mzz_ok d e f g
  · exact case_mzp_ok d e f g
  · exact case_mpm_ok d e f g
  · exact case_mpz_ok d e f g
  · exact case_mpp_ok d e f g
  · exact case_zmm_ok d e f g
  · exact case_zmz_ok d e f g
  · exact case_zmp_ok d e f g
  · exact case_zzm_ok d e f g
  · exact case_zzz_ok d e f g
  · exact case_zzp_ok d e f g
  · exact case_zpm_ok d e f g
  · exact case_zpz_ok d e f g
  · exact case_zpp_ok d e f g
  · exact case_pmm_ok d e f g
  · exact case_pmz_ok d e f g
  · exact case_pmp_ok d e f g
  · exact case_pzm_ok d e f g
  · exact case_pzz_ok d e f g
  · exact case_pzp_ok d e f g
  · exact case_ppm_ok d e f g
  · exact case_ppz_ok d e f g
  · exact case_ppp_ok d e f g
#print axioms complete

theorem ternary (i : T) : -1 ≤ val i ∧ val i ≤ 1 := by
  cases i <;> decide
def bit (x : Bool) : Int := if x then 1 else 0
def diff (x y : Bool) : T := if x == y then z else if x then p else m
theorem difference (x y : Bool) : val (diff x y) = bit x - bit y := by
  cases x <;> cases y <;> decide
/- For any three B columns, the B coefficients are -1,1,0.
   They are balanced and nonzero. The A coefficients have
   sum zero and cancel B on all seven remaining rows. -/
theorem blocks_every_triple (B : Fin 3 → Fin 7 → Bool) :
    ∃ x : Coeff,
      val x.c0 + val x.c1 + val x.c2 + val x.c3 + val x.c4 + val x.c5 + val x.c6 + val x.c7 + val x.c8 + val x.c9 + val x.c10 + val x.c11 + val x.c12 = 0 ∧
      val x.c1 + val x.c4 + val x.c7 + val x.c10 + val x.c12 = bit (B 0 0) - bit (B 1 0) ∧
      val x.c2 + val x.c4 + val x.c8 + val x.c9 + val x.c12 = bit (B 0 1) - bit (B 1 1) ∧
      val x.c3 + val x.c4 + val x.c8 + val x.c10 + val x.c11 = bit (B 0 2) - bit (B 1 2) ∧
      val x.c5 + val x.c7 + val x.c8 + val x.c9 + val x.c10 = bit (B 0 3) - bit (B 1 3) ∧
      val x.c6 + val x.c8 + val x.c10 + val x.c12 = bit (B 0 4) - bit (B 1 4) ∧
      val x.c7 + val x.c8 + val x.c11 + val x.c12 = bit (B 0 5) - bit (B 1 5) ∧
      val x.c9 + val x.c10 + val x.c11 + val x.c12 = bit (B 0 6) - bit (B 1 6) := by
  refine ⟨table (diff (B 0 0) (B 1 0)) (diff (B 0 1) (B 1 1)) (diff (B 0 2) (B 1 2)) (diff (B 0 3) (B 1 3)) (diff (B 0 4) (B 1 4)) (diff (B 0 5) (B 1 5)) (diff (B 0 6) (B 1 6)), ?_⟩
  have h := complete (diff (B 0 0) (B 1 0)) (diff (B 0 1) (B 1 1)) (diff (B 0 2) (B 1 2)) (diff (B 0 3) (B 1 3)) (diff (B 0 4) (B 1 4)) (diff (B 0 5) (B 1 5)) (diff (B 0 6) (B 1 6))
  simp only [valid, Bool.and_eq_true, beq_iff_eq, difference] at h
  exact ⟨h.1.1.1.1.1.1.1, h.1.1.1.1.1.1.2, h.1.1.1.1.1.2,
    h.1.1.1.1.2, h.1.1.1.2, h.1.1.2, h.1.2, h.2⟩
#print axioms blocks_every_triple
end Branch
