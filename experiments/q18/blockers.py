#!/usr/bin/env python3
"""Verify the minimum number of old columns needed to block any new one.

Rust generates shortest preimages. Lean checks all upper witnesses by
kernel reduction. The optional Z3 run independently excludes a shorter
representation of one extremal target per class.
"""
from argparse import ArgumentParser
from collections import Counter
from itertools import product
from pathlib import Path
import os
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory

from independent_lift import HERE, parse, require

TARGETS = list(product((-1, 0, 1), repeat=5))
LEAN = HERE.parent/'lean' if (HERE.parent/'lean').is_dir() else HERE.parent/'q16'/'lean'


def check(catalogue, witnesses):
    matrices = list(parse(catalogue))
    require(len(witnesses) == len(matrices)*243, 'missing coverage witness')
    cases = []
    for i, cols in enumerate(matrices):
        block = witnesses[243*i:243*(i+1)]
        for target, line in zip(TARGETS, block):
            require(len(line)==11 and set(line)<=set('-0+'), 'bad coefficients')
            z = ['-0+'.index(x)-1 for x in line]
            actual = tuple(sum(c*v for c,v in zip(z,row)) for row in zip(*cols))
            require(target == actual, 'wrong image')
        weights = [11-line.count('0') for line in block]
        radius = max(weights)
        cases.append((cols, block, radius, TARGETS[weights.index(radius)]))
    require(Counter(case[2] for case in cases) == {5:12, 6:18}, 'wrong radii')
    return cases


def smt(cases):
    # The extremal target for each matrix refutes every smaller universal bound.
    names = [f'x{i}' for i in range(11)]
    text = ['(set-logic QF_LIA)']
    for x in names:
        text += [f'(declare-const {x} Int)', f'(assert (<= (- 1) {x} 1))']
    support = '(+ '+' '.join(f'(ite (= {x} 0) 0 1)' for x in names)+')'
    for cols, _, radius, target in cases:
        text += ['(push 1)', f'(assert (< {support} {radius}))']
        for row, v in zip(zip(*cols), target):
            total = ' '.join(x if c==1 else f'(- {x})' for x,c in zip(names,row) if c)
            rhs = '(- 1)' if v==-1 else str(v)
            text.append(f'(assert (= (+ {total}) {rhs}))')
        text += ['(check-sat)', '(pop 1)']
    return '\n'.join(text)+'\n'


def lean_source(cases):
    text = ['''import Std
namespace Coverage
set_option maxHeartbeats 12000000
set_option maxRecDepth 4000
inductive T where | m | z | p
open T
def val : T → Int | m => -1 | z => 0 | p => 1
def wt : T → Nat | z => 0 | _ => 1
def pick {α : Type} (i : T) (x y w : α) : α :=
  match i with | m => x | z => y | p => w
def all3 (f : T → Bool) := f m && f z && f p
theorem cover {f : T → Bool} (h : all3 f = true) (i : T) : f i = true := by
  simp only [all3, Bool.and_eq_true] at h
  cases i with | m => exact h.1.1 | z => exact h.1.2 | p => exact h.2
structure Coeff where''']
    text.extend(f'  x{i} : T' for i in range(11))
    text.append('def size (x : Coeff) : Nat := '+' + '.join(f'wt x.x{i}' for i in range(11)))
    for k,(cols, block, r, _) in enumerate(cases, 1):
        lines = iter(block)

        def tree(level):
            if level==5:
                return '⟨'+','.join('mzp'['-0+'.index(v)] for v in next(lines))+'⟩'
            return '(pick '+'abcde'[level]+'\n    '+'\n    '.join(tree(level+1) for _ in range(3))+')'

        text += [f'def table{k} (a b c d e : T) : Coeff :=', '  '+tree(0),
                 f'def valid{k} (a b c d e : T) (x : Coeff) : Bool :=',
                 f'  decide (size x ≤ {r}) &&']
        equations = []
        for row, v in zip(zip(*cols), 'abcde'):
            total = ' '.join(f"{'+' if c==1 else '-'} val x.x{i}" for i,c in enumerate(row) if c)
            equations.append(f'  (0 {total} == val {v})')
        text += [' &&\n'.join(equations),
                 f'theorem covers{k} (a b c d e : T) : ∃ x, valid{k} a b c d e x = true := by',
                 '  have h : all3 (fun a => all3 (fun b => all3 (fun c => all3 (fun d => all3 (fun e =>',
                 f'    valid{k} a b c d e (table{k} a b c d e)))))) = true := by decide +kernel',
                 f'  exact ⟨table{k} a b c d e, cover (cover (cover (cover (cover h a) b) c) d) e⟩',
                 f'#print axioms covers{k}']
    return '\n'.join(text+['end Coverage',''])


def audit(exe, lean=False, z3=False, emit=None):
    source = HERE/'catalogue.txt'
    witnesses = subprocess.check_output([exe,'--witnesses'],text=True,input=source.read_text())
    cases = check(source, witnesses.splitlines())
    print('All 7,290 targets covered. Maximum minimum support is five in 12 classes and six in 18.')
    if z3 or emit:
        query = smt(cases)
        if emit:
            (emit/'coverage.smt2').write_text(query)
        if z3:
            answers = subprocess.check_output(['z3','-in'],text=True,input=query).splitlines()
            require(answers == ['unsat']*30, 'smaller representation or solver failure')
            print('Z3 excluded a smaller bound in every class.')
    if lean or emit:
        with TemporaryDirectory() as tmp:
            path = (emit or Path(tmp))/'Coverage.lean'
            path.write_text(lean_source(cases))
            if lean:
                binary = os.environ.get('LEAN') or shutil.which('lean') or Path.home()/'.elan/bin/lean'
                result = subprocess.run([binary,str(path.resolve())],cwd=LEAN,text=True,
                                        stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
                reports = re.findall(r'depends on axioms: \[([^\]]+)\]',result.stdout)
                require(result.returncode==0 and 'warning:' not in result.stdout and len(reports)==30
                        and all(set(r.split(', ')) <= {'propext','Classical.choice','Quot.sound'}
                                for r in reports), 'Lean check failed: '+result.stdout[:750])
                print('Lean verified all 30 universal coverage statements.')


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--lean', action='store_true')
    parser.add_argument('--z3', action='store_true')
    parser.add_argument('--emit', type=Path, help='keep generated Lean and SMT statements')
    args = parser.parse_args()
    if args.emit:
        args.emit.mkdir(parents=True, exist_ok=True)
    from verify import build
    with TemporaryDirectory() as tmp:
        audit(build(tmp, 'pair18'), args.lean, args.z3, args.emit)
