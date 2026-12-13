#!/usr/bin/env python3
"""Audit the five-row ternary catalogue and the restricted Q18 results."""
from argparse import ArgumentParser
from pathlib import Path
import os
import subprocess
import tempfile
from independent_lift import HERE, control, verify_lifts, require
from blockers import audit
from minor import histogram

RECORD = HERE / 'records'
COUNTS = {
    11: 'counts 1 4 31 345 5131 85502 1320609 13416240 82722266 199478304 56778386 108\n'
        'frontier=5131\nclasses=30\n',
    12: 'counts 1 4 31 340 5044 82412 1253260 12596447 75236641 181059378 53634649 106 0\n'
        'frontier=5044\nclasses=0\n',
}


def build(tmp, name):
    exe = Path(tmp) / name
    subprocess.run([os.environ.get('RUSTC', 'rustc'), '--edition=2021', '-O', '-C', 'target-cpu=native',
                    str(HERE/(name+'.rs')),
                    '-o', str(exe)], check=True)
    return exe


def certificate(name):
    path = HERE.parent/'certificates'/name
    if not path.exists():
        path = HERE.parent.parent/'matrices'/name
    return path.read_text().splitlines()


def replay(tmp, exhaustive, repair):
    data = (HERE/'catalogue.txt').read_text()
    require(control(RECORD/'alternate.txt') == control(HERE/'catalogue.txt'),
            'the two catalogues disagree up to symmetry')
    summary = 'prefixes=85502 lists=324 classes=30\n'
    require((RECORD/'alternate-summary.txt').read_text() == summary, 'wrong independent totals')
    for n in (11, 12):
        expected = (data if n == 11 else '') + COUNTS[n]
        require((RECORD/f'cat{n}.txt').read_text() == expected, 'invalid catalogue record')
    if exhaustive:
        program = build(tmp, 'catalogue')
        for n in (11, 12):
            result = subprocess.check_output([program, str(n), '6', '1', '0'], text=True)
            require(result == (RECORD/f'cat{n}.txt').read_text(), f'width {n} differs')
            print(f'Exhaustive width-{n} search matched.')
        other = subprocess.run([build(tmp, 'alternate')], text=True, capture_output=True, check=True)
        require(other.stdout == (RECORD/'alternate.txt').read_text() and other.stderr == summary,
                'alternate enumeration mismatch')
        print('Independent five-column prefix search matched.')
    else:
        print('Checked saved totals only. Use --full for the exhaustive catalogue.')
    pairs = build(tmp, 'pair18')
    audit(pairs)
    paired = subprocess.check_output([pairs], text=True, input=data)
    require(paired == (RECORD/'pair18.txt').read_text() and
            paired.endswith('matrices=7232028672 survivors=0\n'), 'paired replay failed')
    print(paired.strip())
    rows = (HERE/'seeds/near64.txt').read_text().splitlines()
    require(len(rows) == 10 and all(len(r)==18 and set(r)<=set('+-') for r in rows),
            'bad width-18 example')
    signs = [int(r.replace('+','1').replace('-','0'), 2) for r in rows]
    seen, relations = {}, set()
    count = 0
    for x in range(1<<18):
        signature = tuple((x^r).bit_count() for r in signs)
        if signature in seen:
            y = seen[signature]
            require(y is not None, 'unexpected group of three')
            relations.add((x & ~y, y & ~x))
            seen[signature] = None
            count += 1
        else:
            seen[signature] = x
    require(count == 64 and len(relations)==1 and
            all((a|b).bit_count()==12 for a,b in relations), 'wrong collision spectrum')
    print('Q18 example has 64 two-key groups and 262,016 singletons.')
    winner = certificate('beta_Q18_le_10.txt')
    keys = [int(r.replace('+','1').replace('-','0'), 2) for r in winner]
    require(len(keys) == 10 and all(len(r)==18 and set(r)<=set('+-') for r in winner),
            'bad ten-sheet strategy')
    del seen
    scores = {bytes((x^r).bit_count() for r in keys) for x in range(1<<18)}
    require(len(scores)==262144, 'duplicate distance list')
    print('Q18 detector gives 262,144 different distance lists.')
    # Normalize the first row and column 3, then remove both. In general
    # detection need not survive, so check every subset sum independently.
    binary = [''.join(str(int((r[j] != r[2]) != (winner[0][j] != winner[0][2])))
                      for j in range(18) if j != 2) for r in winner[1:]]
    require(binary == certificate('M17_le_9.txt'), 'wrong pivot projection')
    require(histogram(binary) == {0:1, 200:56, 300:4}, 'wrong minor histogram')
    sums = {0}
    for c in zip(*binary):
        value = sum(int(v) << (5*i) for i,v in enumerate(c))
        sums |= {v+value for v in sums}
    require(len(sums)==131072, 'bad binary detector')
    print('M17 detector gives 131,072 different subset sums.')
    # Undo the discovery normalizations to expose the six changed entries.
    order = [j for j in range(18) if j not in (0,12,13)] + [0,12,13]
    edits = {(i+1,k+1) for i,r in enumerate(winner) for j,k in enumerate(order)
             if (r[j] != rows[i][k]) ^ (i==0) ^ (rows[0][k]=='-')}
    require(edits == {(3,14),(4,14),(6,14),(7,14),(7,13),(7,1)}, 'unexpected edits')
    # Compare BOTH minimum repairs against the stored certificate after
    # negating its first row. Column permutations and sign flips are free.
    repairs = [[(3,13),(4,14),(6,14),(7,1)], [(3,14),(4,1),(6,1),(7,13)]]
    def normalized(masks):
        columns = [sum(((r>>j)&1)<<i for i,r in enumerate(masks)) for j in range(18)]
        return sorted(min(v,v^1023) for v in columns)
    for changes in repairs:
        changed = signs.copy()
        for i,j in changes:
            changed[i-1] ^= 1 << (18-j)
        require(normalized(changed) == normalized([keys[0]^((1<<18)-1),*keys[1:]]),
                'minimum repair differs from certificate')
    require((RECORD/'edits.txt').read_text().splitlines() ==
            ['rows=3 edits=3 tested=699840 detectors=0',
             'rows=3 edits=4 tested=17845920 detectors=0',
             *(f'edits={changes}' for changes in repairs),
             'rows=4 edits=4 tested=22044960 detectors=2'], 'wrong minimum repairs')
    log = (RECORD/'repair.txt').read_text().splitlines()
    expected = [f'drop={i},{j}' for i in range(10) for j in range(i+1,10)]
    require(log[-1]=='minimum=64' and [l.split()[0] for l in log[:-1]]==expected
            and all(l.endswith(' min=64') for l in log[:-1]), 'bad repair records')
    require((RECORD/'discovery.txt').read_text().splitlines() ==
            ['drop=12289', *winner, 'add=3 range=0..816 tested=353 levels=[343, 22428, 63738, 1]'],
            'discovery record does not reproduce the ten sheets')
    require((RECORD/'extend19.txt').read_text().strip() ==
            'add=4 range=0..816 tested=816 levels=[816, 61923, 187748, 818, 0]',
            'extension count mismatch')
    program = build(tmp, 'repair')
    result = subprocess.check_output([program,'--edits'],text=True,input=chr(10).join(rows))
    require(result == (RECORD/'edits.txt').read_text(), 'minimum repairs replay failed')
    print('Both minimum repairs agree with the ten-row detector up to symmetry.')
    if repair:
        for flags,seed,record in [([],rows,'repair'), (['--columns'],rows,'discovery'),
                                  (['--extend'],winner,'extend19')]:
            output = subprocess.check_output([program,*flags],text=True,input=chr(10).join(seed))
            require(output==(RECORD/(record+'.txt')).read_text(), record+' replay failed')
            print(record, output.splitlines()[-1])
    program = build(tmp, 'lift18')
    output = ''
    for letter, name in zip('abc', ('cohen', 'close', 'deletion')):
        path = HERE/'seeds'/f'{name}.txt'
        if name == 'cohen' and not path.exists():
            path = HERE.parent.parent/'matrices/beta_Q15_le_9.txt'
        rows = ''.join(s+'\n' for s in path.read_text().splitlines() if s and not s.startswith('#'))
        lines = rows.splitlines()
        require(len(lines) == 9 and all(len(r) == 15 and set(r) <= set('+-') for r in lines),
                'invalid 9x15 seed')
        ans = subprocess.check_output([program], text=True, input=rows)
        require(ans.endswith('detectors=0\n'), 'extension found')
        output += f'base15{letter}\n'+ans
        print(name, ans.strip())
    require(output == (RECORD/'lift18.txt').read_text(), 'fixed submatrix replay failed')


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--full', action='store_true', help='regenerate both catalogues')
    parser.add_argument('--python', action='store_true', help='also replay the paired test in Python')
    parser.add_argument('--repair', action='store_true', help='replay row and column replacement searches')
    args = parser.parse_args()
    catalogue = HERE/'catalogue.txt'
    if args.python:
        verify_lifts(catalogue)
    with tempfile.TemporaryDirectory() as tmp:
        replay(tmp, args.full, args.repair)
