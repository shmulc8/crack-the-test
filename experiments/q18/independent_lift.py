#!/usr/bin/env python3
"""Verify every one-column extension of the paired 5+5 lifts in Python.

No C++ routines or integer tables are shared. The signed vectors are
packed linearly in base 32. Every comparison uses at most 18 columns.
"""
from collections import defaultdict
from itertools import combinations, permutations, product
from pathlib import Path
from argparse import ArgumentParser

HERE = Path(__file__).resolve().parent
UNITS = [32**i for i in range(5)]


def require(ok, why):
    if not ok:
        raise ValueError(why)


def code(v):
    return sum(t*w for t, w in zip(v, UNITS))


def sums(cols):
    s = {0}
    for x in cols:
        s.update({t+x for t in s})
    return s


def differences(cols):
    s = {0}
    for x in cols:
        s.update({t+d for t in s for d in (x, -x)})
    return s


def sign_sets():
    """Bit i means that sign basis i can realize the target."""
    types = [code((1,)+tail) for tail in product((-1, 1), repeat=4)]
    hit = defaultdict(int)
    n = 0
    for a in combinations(types, 6):
        if len(sums(a)) < 64:
            continue
        mask = 1 << n
        for v in differences(a):
            hit[v] |= mask
        n += 1
    require(n == 1936, 'sign count')
    return hit, (1 << n) - 1


def parse(path):
    data = path.read_text().splitlines()
    require(len(data) == 180, 'expected 30 matrices')
    for start in range(0, len(data), 6):
        lines = data[start+1:start+6]
        require(all(len(s) == 11 and set(s) <= set('-0+') for s in lines), 'invalid row')
        yield tuple(tuple('-0+'.index(x)-1 for x in c) for c in zip(*lines))


def orbit_key(cols):
    def key(p, flips):
        return tuple(sorted(abs(sum(col[p[i]] * flips[i] for i in range(5))) for col in cols))
    actions = [tuple(x*y for x,y in zip((1,)+t, UNITS)) for t in product((-1,1),repeat=4)]
    return min(key(p, signs) for p in permutations(range(5)) for signs in actions)


def control(path):
    keys = set()
    all_columns = {code(c) for c in product((-1,0,1), repeat=5)}
    for cols in parse(path):
        values = list(map(code, cols))
        require(len(sums(values)) == 2048, 'failed detection on 11 columns')
        require(all_columns <= differences(values), 'a twelfth column can be added')
        key = orbit_key(cols)
        require(key not in keys, 'duplicate equivalence class')
        keys.add(key)
    require(len(keys) == 30, 'incomplete catalogue')
    print('30 inequivalent detectors verified, all 243 ternary columns blocked for each.')
    return keys


def verify_lifts(path):
    hit, all_sets = sign_sets()
    # Normalize the sign in the first row of the new column to +1.
    trials = [(code(tuple((a-b)//2 for a,b in zip(x,y))),
               code(tuple((a+b)//2 for a,b in zip(x,y))))
              for tail in product((-1,1),repeat=4) for y in product((-1,1),repeat=5)
              for x in [(1,)+tail]]
    wanted = {d for d, u in trials}
    count = 0
    for cols in parse(path):
        values = list(map(code, cols))
        holes = [(j, w) for j,col in enumerate(cols) for w,x in zip(UNITS,col) if not x]
        reps = defaultdict(list)
        # Enumerate signed subsets as pairs of disjoint masks. Keep only
        # coefficients acting on the free equal-sign entries.
        subset = [0]
        for v in values:
            subset.extend([x+v for x in subset])
        for pos, a in enumerate(subset):
            rest = 2047 ^ pos
            neg = rest
            while True:
                d = a-subset[neg]
                if d in wanted:
                    reps[d].append(tuple((i, w*(((pos>>j)&1)-((neg>>j)&1)))
                                         for i,(j,w) in enumerate(holes) if ((pos|neg)>>j)&1))
                if not neg:
                    break
                neg = (neg-1) & rest
        require(len(reps[0]) == 1, 'invalid seed')
        for filling in product((-1,1),repeat=len(holes)):
            count += 1
            for d, u in trials:
                left = all_sets
                for terms in reps[d]:
                    target = u - sum(filling[i]*v for i,v in terms)
                    left &= ~hit[target]
                    if not left:
                        break
                require(not left, 'possible extension requires inspection')
    require(count == 7296, 'missing fillings')
    print(f'All {count*len(trials)*1936:,} paired extension trials rejected.')


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('--lifts', action='store_true')
    parser.add_argument('--compare', type=Path, help='another 30-matrix catalogue')
    args = parser.parse_args()
    source = HERE/'catalogue.txt'
    keys = control(source)
    if args.compare:
        require(keys == control(args.compare), 'catalogues disagree')
    if args.lifts:
        verify_lifts(source)
