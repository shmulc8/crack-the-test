#!/usr/bin/env python3
"""Check the Lean lemmas and connect the histogram signs to the 16 types."""
from itertools import combinations
from pathlib import Path
import os
import re
import shutil
import subprocess
from tempfile import TemporaryDirectory
import generate_upper
import generate_upper18

HERE = Path(__file__).resolve().parent


def require(ok, message):
    if not ok:
        raise ValueError(message)


def check_equations():
    source = (HERE/'Walsh.lean').read_text()
    # The ordering of the 16 multiplicity variables is part of the statement.
    types = [tuple(1-2*((i>>j)&1) for j in range(4))+(1-2*(i.bit_count()%2),)
             for i in range(16)]

    def linear(values):
        def terms(sign):
            return ' + '.join(f'x{i}' for i, value in enumerate(values) if value == sign)
        return terms(1)+' - ('+terms(-1)+')'

    terms = ' + '.join(f'x{i}' for i in range(16))
    rows = [f'(total : {terms} = 16)']
    for i, j in combinations(range(5), 2):
        value = linear([v[i]*v[j] for v in types])
        rows.append(f'(orth{i}{j} : {value} = 0)')
    for i, name in enumerate('abcde'):
        value = linear([v[i] for v in types])
        rows.append(f'(moment{name} : {name} = {value})')
    rows += ['(order : a ≥ b ∧ b ≥ c ∧ c ≥ d ∧ d ≥ e ∧ d ≥ -e)',
             '(nonnegative : 0 ≤ x15)']
    for row in rows:
        require(source.count(row) == 2, f'wrong hypothesis {row}')
    for h in ((2,0,0,0,0), (1,1,0,0,0), (0,0,0,0,0)):
        counts = [1+sum(x*y for x,y in zip(v,h))//2 for v in types]
        claim = ' ∧ '.join(f'x{i} = {n}' for i,n in enumerate(counts))
        require(source.count(claim) == 1, 'wrong Walsh conclusion')
    print('The normalized histogram equations match the 16 product-one types.')


def main():
    check_equations()
    for path, expected in generate_upper.files().items():
        require(path.read_text() == expected, f'upper-bound source mismatch in {path}')
    require((HERE/'Upper18.lean').read_text() == generate_upper18.generate(),
            'width-18 proof does not match the supplied matrices')
    lean = os.environ.get('LEAN') or shutil.which('lean') or Path.home()/'.elan/bin/lean'
    version = subprocess.check_output([lean, '--version'], cwd=HERE, text=True)
    print(version.strip())
    for name, expected in [('Split', 5), ('Walsh', 2), ('Canonical', 2),
                           ('Packing', 6), ('Branch', 2), ('Upper', 3), ('Upper18', 2)]:
        proc = subprocess.run([lean, name+'.lean'], cwd=HERE, stdout=subprocess.PIPE,
                              stderr=subprocess.STDOUT, text=True, check=False)
        print(proc.stdout, end='')
        require(proc.returncode == 0, f'{name} failed')
        reports = re.findall(r'depends on axioms: \[([^\]]+)\]', proc.stdout)
        require(len(reports)==expected and 'warning:' not in proc.stdout, 'missing report or warning')
        if name == 'Upper18':
            require("'Upper18.complete' does not depend on any axioms" in proc.stdout and
                    all(f"'Upper18.{theorem}' depends on axioms:" in proc.stdout
                        for theorem in ('m17', 'upper18')), 'missing width-18 theorem')
        for axioms in reports:
            require(set(axioms.split(', ')) <= {'propext','Classical.choice','Quot.sound'},
                    'unexpected axiom')
    # Changing one coefficient destroys balance. Even an untrusted generator
    # that supplies the wrong certificate must fail at kernel checking.
    source = (HERE/'Branch.lean').read_text()
    pos = source.index('⟨', source.index('def case_mmm'))+1
    require(source[pos] in 'mzp', 'missing first witness')
    corrupted = source[:pos]+('p' if source[pos]=='z' else 'z')+source[pos+1:]
    with TemporaryDirectory() as tmp:
        path = Path(tmp)/'Damaged.lean'
        path.write_text(corrupted.split('def case_mmz')[0]+'end Branch\n')
        trial = subprocess.run([lean, str(path)], cwd=HERE, stdout=subprocess.PIPE,
                               stderr=subprocess.STDOUT, text=True)
        require(trial.returncode != 0 and 'decide' in trial.stdout and 'false' in trial.stdout,
                f'no witness-rejection diagnostic: {trial.stdout[:240]}')
    print('A one-coefficient corruption was rejected.')


if __name__ == '__main__':
    main()
