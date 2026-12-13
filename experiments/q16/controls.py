#!/usr/bin/env python3
"""Positive and negative search controls for the Q16 programs."""
from itertools import combinations
from pathlib import Path
import subprocess
import tempfile
from reproduce import ROOT, build, require


def check_witness(row):
    a, b = row.removeprefix('WITNESS A ').split(' B ')
    A = list(map(int, a.split()))
    B = list(map(int, b.split()))
    require(len(A)+len(B) == 15, 'bad control width')
    # Test via direct integer measurements, with no balanced-sum routine.
    sums = {0}
    for second, block in [(1, A), (-1, B)]:
        for x in block:
            column = [1, second]+[1-2*((x>>i)&1) for i in range(7)]
            value = sum(v*32**i for i, v in enumerate(column))
            sums.update({s+value for s in sums})
    require(len(sums) == 1 << 15, 'false positive in smaller search')


def main():
    with tempfile.TemporaryDirectory() as temp:
        folder = Path(temp)
        exe = build("all", temp)
        # First pivot pair of projective distance five in the 9x15 witness.
        base = [0, 14, 20, 53, 63, 85, 91, 96, 105, 114]
        for m, expected in [(10, 1), (9, 14)]:
            records = [bytes(sorted(x ^ r[0] for x in r)) for r in combinations(base, m)]
            test = folder / 'data'
            test.write_bytes(b''.join(records))
            out = subprocess.run([exe, '--control15', str(m), test],
                                 text=True, stdout=subprocess.PIPE)
            rows = out.stdout.splitlines()
            require(out.returncode == 1 and len(rows) == expected+1
                    and f'found={expected} ' in rows[-1], 'positive control count')
            for line in rows[:-1]:
                check_witness(line)
            if m == 10:
                require(rows[0].endswith(' B 118 88 71 51 45'), 'missed 9x15 witness')
            print(f'Width 15 with {m} base columns gave {expected} verified completions.')
        invalid = subprocess.run([exe, '6', '1', '64', '0'], capture_output=True)
        require(invalid.returncode == 2, 'accepted unsupported frontier split')
        complete = exe
        result = subprocess.run([complete, '7', '2'], text=True, capture_output=True, check=True)
        expected = (ROOT/'records/bases.txt').read_text().splitlines()[:4]
        require(result.stdout.splitlines()[:4] == expected, 'base enumerator control')
        print('Four-set orbit and exact membership checks passed through width seven.')


if __name__ == '__main__':
    main()
