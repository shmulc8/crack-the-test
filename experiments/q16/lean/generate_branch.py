"""Produce the witness table for one complete width-13 base.

This generator is outside the trusted proof. Lean checks both the
individual witnesses and that all 3^7 possibilities occur.
"""
from itertools import product
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BASE = (0, 1, 2, 4, 7, 8, 16, 41, 62, 74, 93, 100, 115)
VARS = 'abcdefg'


def witnesses():
    # Enumerate disjoint masks with the same number of occupied positions.
    vectors = [tuple((x >> i) & 1 for i in range(7)) for x in BASE]
    sums = [(0,)*7]
    for col in vectors:
        sums += [tuple(x+y for x,y in zip(s, col)) for s in sums]
    found = {}
    for p, left in enumerate(sums):
        r = ((1 << 13)-1) ^ p
        t = r
        while True:
            if t.bit_count() == p.bit_count():
                diff = tuple(x-y for x,y in zip(left, sums[t]))
                if all(-1 <= x <= 1 for x in diff) and diff not in found:
                    found[diff] = ''.join('p' if p>>i&1 else 'm' if t>>i&1 else 'z'
                                          for i in range(13))
            if not t:
                break
            t = (t-1)&r
    return found


def main():
    data = witnesses()
    if len(data) != 2187:
        raise ValueError(f'only {len(data)} differences')
    lines = ['import Std', 'namespace Branch',
             'set_option maxHeartbeats 8000000', 'set_option maxRecDepth 4000',
             'inductive T where | m | z | p', 'open T',
             'def val : T → Int | m => -1 | z => 0 | p => 1',
             'def pick {α : Type} (i : T) (x y w : α) : α :=',
             '  match i with | m => x | z => y | p => w',
             'structure Coeff where']
    lines += [f'  c{i} : T' for i in range(13)]
    args = ' '.join(VARS)
    cols = ' '.join(map(str, BASE))
    lines += [f'/- Columns of A, low bit first: {cols}. -/',
              f'def valid ({args} : T) (x : Coeff) : Bool :=']
    equations = []
    for i in range(-1, 7):
        terms = [f'val x.c{j}' for j,v in enumerate(BASE) if i < 0 or v>>i&1]
        rhs = '0' if i < 0 else 'val '+VARS[i]
        equations.append('  ('+' + '.join(terms)+' == '+rhs+')')
    lines.append(' &&\n'.join(equations))
    lines += ['def all3 (f : T → Bool) := f m && f z && f p',
              'theorem cover {f : T → Bool} (h : all3 f = true) (i : T) : f i = true := by',
              '  simp only [all3, Bool.and_eq_true] at h',
              '  cases i with | m => exact h.1.1 | z => exact h.1.2 | p => exact h.2']

    def tree(prefix, level, leaf):
        if len(prefix) == level:
            return leaf(prefix)
        var = VARS[len(prefix)]
        return f'(pick {var}\n    '+ '\n    '.join(tree(prefix+(x,), level, leaf)
                                                    for x in (-1,0,1))+')'

    def name(t):
        return 'case_' + ''.join('mzp'[x+1] for x in t)

    def value(t):
        return '⟨'+','.join(data[t])+'⟩'

    for prefix in product((-1,0,1), repeat=3):
        tag = name(prefix)
        fixed = ' '.join('mzp'[x+1] for x in prefix)
        lines += [f'def {tag} (d e f g : T) : Coeff :=', '  '+tree(prefix,7,value),
                  f'theorem {tag}_ok : ∀ d e f g, valid {fixed} d e f g ({tag} d e f g) = true := by',
                  '  have h : all3 (fun d => all3 (fun e => all3 (fun f => all3 (fun g =>',
                  f'    valid {fixed} d e f g ({tag} d e f g))))) = true := by decide +kernel',
                  '  exact fun d e f g => cover (cover (cover (cover h d) e) f) g']
    lines += [f'def table ({args} : T) : Coeff :=',
              '  '+tree((),3,lambda prefix:'('+name(prefix)+' d e f g)'),
              f'theorem complete ({args} : T) : valid {args} (table {args}) = true := by',
              '  cases a <;> cases b <;> cases c']
    lines += [f'  · exact {name(prefix)}_ok d e f g'
              for prefix in product((-1,0,1), repeat=3)]
    lines += ['#print axioms complete', '',
              'theorem ternary (i : T) : -1 ≤ val i ∧ val i ≤ 1 := by',
              '  cases i <;> decide',
              'def bit (x : Bool) : Int := if x then 1 else 0',
              'def diff (x y : Bool) : T := if x == y then z else if x then p else m',
              'theorem difference (x y : Bool) : val (diff x y) = bit x - bit y := by',
              '  cases x <;> cases y <;> decide',
              '/- For any three B columns, the B coefficients are -1,1,0.',
              '   They are balanced and nonzero. The A coefficients have',
              '   sum zero and cancel B on all seven remaining rows. -/',
              'theorem blocks_every_triple (B : Fin 3 → Fin 7 → Bool) :',
              '    ∃ x : Coeff,']
    linear = []
    for i in range(-1, 7):
        terms = [f'val x.c{j}' for j,v in enumerate(BASE) if i < 0 or v>>i&1]
        rhs = '0' if i < 0 else f'bit (B 0 {i}) - bit (B 1 {i})'
        linear.append('      '+' + '.join(terms)+' = '+rhs)
    lines += [' ∧\n'.join(linear)+' := by']
    target = ' '.join(f'(diff (B 0 {i}) (B 1 {i}))' for i in range(7))
    lines += [f'  refine ⟨table {target}, ?_⟩', f'  have h := complete {target}',
              '  simp only [valid, Bool.and_eq_true, beq_iff_eq, difference] at h',
              '  exact ⟨h.1.1.1.1.1.1.1, h.1.1.1.1.1.1.2, h.1.1.1.1.1.2,',
              '    h.1.1.1.1.2, h.1.1.1.2, h.1.1.2, h.1.2, h.2⟩',
              '#print axioms blocks_every_triple', 'end Branch']
    (ROOT/'Branch.lean').write_text('\n'.join(lines)+'\n')


if __name__ == '__main__':
    main()
