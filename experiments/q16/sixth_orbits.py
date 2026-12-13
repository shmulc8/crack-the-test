"""Canonical six-row extensions of the three 9-by-16 distance-seven frames.

Regenerate the Walsh frames and check six.csv beside this script.
Each row is a six-row sign matrix encoded as 16-bit +1 masks.
"""
from itertools import permutations
from math import prod
import argparse
from pathlib import Path

HERE = Path(__file__).resolve().parent
ALL16 = 0xffff
ALL5 = 31
PERMS = tuple(permutations(range(5)))

def dot(a, b):
    return 16 - 2 * ((a ^ b).bit_count())

def transform_type(v, p, s):
    y = 0
    for i in range(5):
        y |= ((((v >> p[i]) & 1) ^ ((s >> i) & 1)) << i)
    return y

def canonical_type(v):
    return min(v, v ^ ALL5)

def rows_from_hist(hist):
    columns = [t if t & 1 else t ^ ALL5 for t in hist]
    return tuple(sum(((t >> i) & 1) << j for j, t in enumerate(columns)) for i in range(5))

def hist_of_rows(rows):
    return tuple(sorted(canonical_type(sum(((r >> j) & 1) << i for i, r in enumerate(rows))) for j in range(16)))

def signed_row_group():
    for p in PERMS:
        for signs in range(32):
            yield p, signs

def frame_stabilizer(hist):
    types = sorted(set(hist))
    mult = {t: hist.count(t) for t in types}
    reps = {t: (t if t & 1 else t ^ ALL5) for t in types}
    actions = []
    for p, signs in signed_row_group():
        dest = {}
        flip = {}
        valid = True
        for t in types:
            y = transform_type(reps[t], p, signs)
            u = canonical_type(y)
            if u not in mult or mult[u] != mult[t]:
                valid = False
                break
            dest[t] = u
            flip[t] = int(y != reps[u])
        if valid:
            actions.append((dest, flip))
    return types, mult, actions

def candidate_counts(hist, rows):
    types = sorted(set(hist))
    by_type = {t: [] for t in types}
    for j, t in enumerate(hist):
        by_type[t].append(j)
    candidates = set()
    for x in range(1 << 16):
        if x > (x ^ ALL16):
            continue
        if any(abs(dot(x, r)) not in (0, 2) for r in rows):
            continue
        counts = tuple(sum((x >> j) & 1 for j in by_type[t]) for t in types)
        candidates.add(counts)
    return types, by_type, candidates

def transformed(counts, types, mult, action):
    dest, flip = action
    idx = {t: i for i, t in enumerate(types)}
    result = [0] * len(types)
    for i, t in enumerate(types):
        u = dest[t]
        result[idx[u]] = mult[t] - counts[i] if flip[t] else counts[i]
    return tuple(result)

def matrix_from_counts(hist, types, by_type, counts):
    frame = list(rows_from_hist(hist))
    sixth = 0
    k_by_type = dict(zip(types, counts))
    for t, positions in by_type.items():
        for j in positions[:k_by_type[t]]:
            sixth |= 1 << j
    return tuple(frame + [sixth])

def walsh_frames():
    # With first coordinate positive, each projective type occurs once
    # in the loop. Its multiplicity is 1 + sum(h_i*chi_i)/2.
    for h in ((2, 0, 0, 0, 0), (1, 1, 0, 0, 0), (0, 0, 0, 0, 0)):
        hist = []
        for v in range(1, 32, 2):
            signs = [1 if (v >> i) & 1 else -1 for i in range(5)]
            value = sum(a*x for a, x in zip(h, signs))*prod(signs)
            hist += [canonical_type(v)]*(1+value//2)
        hist = tuple(sorted(hist))
        rows = rows_from_hist(hist)
        if len(hist) != 16 or any(dot(x, y) for i, x in enumerate(rows) for y in rows[:i]):
            raise ValueError('invalid Walsh frame')
        yield hist, rows


def generate():
    frames = dict(walsh_frames())
    all_matrices = []
    report = []
    for frame_id, hist in enumerate(sorted(frames)):
        rows = frames[hist]
        types, mult, actions = frame_stabilizer(hist)
        types2, by_type, candidates = candidate_counts(hist, rows)
        if types != types2:
            raise ValueError("type order mismatch")
        # A candidate's canonical orbit key is its lexicographically least image.
        unseen = set(candidates)
        canonical = []
        while unseen:
            v = min(unseen)
            orbit = {transformed(v, types, mult, action) for action in actions}
            if v not in orbit:
                raise ValueError("stabilizer missed identity")
            canonical.append(min(orbit))
            unseen.difference_update(orbit)
        canonical.sort()
        mats = [matrix_from_counts(hist, types, by_type, v) for v in canonical]
        if any(m[0] != ALL16 for m in mats) or len(mats) != len(set(mats)):
            raise ValueError("wrong pivot or duplicate representatives")
        all_matrices.extend(mats)
        report.append((frame_id, len(types), len(actions), len(candidates), len(canonical)))

    return all_matrices, report


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--write', action='store_true', help='replace six.csv with a fresh enumeration')
    args = parser.parse_args()
    mats, report = generate()
    if report != [(0, 8, 384, 160, 7), (1, 12, 96, 447, 23), (2, 16, 3840, 2319, 11)]:
        raise ValueError(report)
    out = HERE / 'six.csv'
    data = ''.join(','.join(map(str, row)) + '\n' for row in mats)
    if args.write:
        out.write_text(data)
    if out.read_text() != data:
        raise ValueError('six.csv differs from the regenerated list')
    print('Verified three Walsh frames and all 41 six-row representatives.')


if __name__ == '__main__':
    main()
