#!/usr/bin/env python3
"""Verify the Q16 proof records, replay the frame search or run the 64 parts."""
from argparse import ArgumentParser
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

from sixth_orbits import generate

ROOT = Path(__file__).resolve().parent
REC = ROOT / 'records'
PARTS = 64
MASK = (1 << 64)-1
COUNT = re.compile(r'm=(\d+) count=(\d+) xor=([0-9a-f]{16}) sum=([0-9a-f]{16})')
CHECK = re.compile(r'm=(\d+) checked=(\d+) cliques=(\d+) rows=(\d+) tables=(\d+) '
                   r'passes=(\d+) found=(\d+) extensions=(\d+)')
FIELDS = ('checked','cliques','rows','tables','passes','found','extensions')
FRAME_RESULT = 'frames=3 sixth=41 rows=41883 pairs=8531804 triples=467587134 direct=2342 found=0'


def require(test, why):
    if not test:
        raise ValueError(why)


def source_id():
    return sha256(b'\x00'.join((ROOT / name).read_bytes()
                    for name in ('all.rs', 'split.rs'))).hexdigest()


def certificate(name):
    """Use canonical repo files. The standalone archive embeds exact copies."""
    local = ROOT/'certificates'/name
    if local.exists():
        return local
    if name == 'beta_Q19_le_11.txt':
        return ROOT.parent/'paired-rows'/'seeds'/name
    if name == 'near448.txt':
        return ROOT.parent/'finite-bounds'/'near_Q16_pairs.txt'
    return ROOT.parent.parent/'matrices'/name


def certificates():
    for filename, height, width, alphabet in [
        ('beta_Q15_le_9.txt', 9, 15, '+-'), ('beta_Q17_le_10.txt', 10, 17, '+-'),
        ('lean_Q17.txt', 10, 17, '+-'), ('beta_Q18_le_10.txt', 10, 18, '+-'),
        ('beta_Q19_le_11.txt', 11, 19, '+-'),
        ('M14_le_8.txt', 8, 14, '01'), ('M16_le_9.txt', 9, 16, '01'),
        ('M17_le_9.txt', 9, 17, '01')]:
        rows = [s.strip() for s in certificate(filename).read_text().splitlines()
                if s.strip() and not s.startswith('#')]
        require(len(rows) == height and all(len(s) == width and set(s) <= set(alphabet)
                                          for s in rows), filename)
        # The absolute value of a coordinate in a difference of two
        # subset sums is <= width < 32. There is no base-32 alias.
        sums = {0}
        for col in zip(*rows):
            code = sum({'1': 1, '0': 0, '+': 1, '-': -1}[c] * 32**j
                       for j, c in enumerate(col))
            sums.update({x+code for x in sums})
        require(len(sums) == 2**width, f'collision in {filename}')
        print(f'{filename} verified {len(sums)} distinct answers')


def frames():
    matrices, report = generate()
    data = ''.join(','.join(map(str, row))+'\n' for row in matrices)
    require(report == [(0, 8, 384, 160, 7), (1, 12, 96, 447, 23), (2, 16, 3840, 2319, 11)]
            and (ROOT/'six.csv').read_text() == data, 'incomplete six-row list')
    require((REC/'frames.txt').read_text().strip() == FRAME_RESULT, 'bad frame totals')
    cost = (REC/'cost.txt').read_text().splitlines()
    require(cost[:2] == ['frames=3 sixth=41 rows=41883 pairs=8531804 triples=467587134',
                         'best=544 equal=42 max_shortest_support=10'], 'bad cost record')
    masks = list(map(int, cost[2].split()[1:]))
    require(len(masks) == 9 and all(0 <= x < 65536 for x in masks), 'bad cost witness')
    require(all(7 <= (x ^ y).bit_count() <= 9 for i, x in enumerate(masks) for y in masks[:i]),
            'witness violates distance restriction')
    seen = {}
    collisions = 0
    shortest = 17
    for x in range(65536):
        key = tuple((x ^ y).bit_count() for y in masks)
        bucket = seen.setdefault(key, [])
        collisions += len(bucket)
        for other in bucket:
            shortest = min(shortest, (x ^ other).bit_count())
        bucket.append(x)
    require(collisions == 544, 'wrong number of unresolved pairs')
    print(f'Frame witness has {collisions} unresolved pairs, shortest distance {shortest}.')
    near = certificate('near448.txt').read_text().splitlines()
    require(len(near) == 9 and all(len(r) == 16 and set(r) <= set('+-') for r in near),
            'invalid unrestricted example')
    masks = [int(r.replace('+','1').replace('-','0'), 2) for r in near]
    census = Counter(tuple((x ^ y).bit_count() for y in masks) for x in range(65536))
    require(Counter(census.values()) == {1: 64640, 2: 448}, 'invalid 448-pair example')
    near = (ROOT/'certificates/near368.txt').read_text().splitlines()
    require(len(near) == 9 and all(len(r) == 16 and set(r) <= set('+-') for r in near),
            'invalid 368-pair example')
    masks = [int(r.replace('+','0').replace('-','1'), 2) for r in near]
    census = Counter(tuple((x ^ y).bit_count() for y in masks) for x in range(65536))
    require(Counter(census.values()) == {1: 64812, 2: 356, 3: 4}, 'invalid 368-pair example')
    print('Unrestricted examples have 448 and 368 unresolved pairs.')
    print('Three Walsh frames and 41 sixth-row representatives verified.')
    return data


def build(name, temp):
    exe = Path(temp) / name
    subprocess.run([os.environ.get('RUSTC', 'rustc'), '--edition=2021', '-O', '-C', 'target-cpu=native',
                    str(ROOT / (name+'.rs')), '-o', str(exe)], check=True)
    return exe


def frame_replay(temp, data, scalar):
    exe = build('frames', temp)
    for name in (['complete', 'cost', 'scalar'] if scalar else ['complete', 'cost']):
        result = subprocess.run([exe, name], text=True, input=data,
                                stdout=subprocess.PIPE, check=True)
        output = result.stdout.strip()
        expected = (FRAME_RESULT if name == 'complete'
                    else 'Direct Hamming check passed for all 467587134 triples.')
        if name == 'cost':
            expected = (REC/'cost.txt').read_text().strip()
        require(output == expected, f'{name} replay mismatch')
        print(output)


def parse_bases(lines, first):
    data = {}
    for m, line in enumerate(lines, first):
        a = COUNT.fullmatch(line)
        require(a and int(a[1]) == m, f'malformed base record {line}')
        data[m] = int(a[2]), int(a[3], 16), int(a[4], 16)
    require(set(data) == set(range(first, 15)), 'missing base levels')
    require(data[14] == (0, 0, 0), '8x14 exclusion failed')
    return data


def parse_part(i, text):
    lines = text.splitlines()
    require(len(lines) == 14 and lines[0] == f'part={i}/{PARTS}', f'bad part {i}')
    bases = parse_bases(lines[1:10], 6)
    checked = Counter()
    for m, line in enumerate(lines[10:], 10):
        a = CHECK.fullmatch(line)
        require(a and int(a[1]) == m, f'bad extension record {line}')
        n, cliques, rows, tables, passes, found, extra = map(int, a.groups()[1:])
        require(n <= bases[m][0] and found == passes == 0 and passes <= rows <= cliques
                and tables <= min(n, rows) and extra == (128*bases[m][0] if m == 13 else 0),
                f'bad extension totals {line}')
        for field, value in zip(FIELDS, a.groups()[1:]):
            checked[m,field] = int(value)
    require(bases[6][0] == len(range(i, 16557, PARTS)), 'wrong frontier share')
    return bases, checked


def records(lines=None):
    if lines is None:
        lines = (REC/'shards.txt').read_text().splitlines()
    require(len(lines) == 1+PARTS*14 and lines[0] == 'sources='+source_id(),
            'missing shard or mismatched sources')
    parts = ['\n'.join(lines[1+14*i:15+14*i])+'\n' for i in range(PARTS)]
    total = {m: (0, 0, 0) for m in range(6, 15)}
    counts = Counter()
    for i, part in enumerate(parts):
        bases, checked = parse_part(i, part)
        counts.update(checked)
        for m, (n, x, s) in bases.items():
            a, b, c = total[m]
            total[m] = a+n, b^x, (c+s)&MASK
    ref = parse_bases((REC/'bases.txt').read_text().splitlines(), 4)
    require(all(ref[m] == total[m] for m in total), 'shard totals differ from unsharded run')
    rows = []
    for m in range(10, 14):
        totals = ' '.join(f'{k}={counts[m,k]}' for k in FIELDS)
        rows.append(f'm={m} {totals}')
        print(f'{ref[m][0]} bases', rows[-1])
    require(rows == (REC/'totals.txt').read_text().splitlines(),
            'extension counts differ from the separate block search')
    return parts


def assemble(directory):
    header = 'sources='+source_id()
    lines = [header]
    for i in range(PARTS):
        part = (directory/f'part-{i:02d}.txt').read_text().splitlines()
        require(len(part)==15 and part[0]==header, f'stale checkpoint {i}')
        lines.extend(part[1:])
    parts = records(lines)
    verify_run(directory, parts)
    return '\n'.join(lines)+'\n'


def verify_run(directory, parts):
    for i, expected in enumerate(parts):
        path = directory / f'part-{i:02d}.txt'
        require(path.is_file() and path.read_text() == 'sources='+source_id()+'\n'+expected,
                f'missing or incorrect checkpoint {path}')
    print(f'All {PARTS} checkpoints match the records.')


def replay(temp, directory, wanted, jobs, parts, fresh):
    directory.mkdir(parents=True, exist_ok=True)
    exe = build('all', temp)
    code = 'sources='+source_id()+'\n'
    def job(i):
        path = directory / f'part-{i:02d}.txt'
        expected = code+parts[i]
        if path.exists() and not fresh:
            require(path.read_text() == expected, f'stale or invalid result {path}')
            print(f'valid checkpoint {i}', flush=True)
            return
        proc = subprocess.run([exe, '14', '1', str(PARTS), str(i)],
                              capture_output=True, text=True, check=True)
        logs = proc.stderr.splitlines()
        require(len(logs) == 3 and logs[:2] == ['four-set orbits: 203', f'frontier=16557 part={i}/{PARTS}']
                and re.fullmatch(r'seconds=\d+\.\d+', logs[-1]), f'incomplete part {i}')
        actual = code+f'part={i}/{PARTS}\n'+proc.stdout
        require(actual == expected, f'part {i} differs from recorded proof')
        tmp = path.with_suffix(f'.{os.getpid()}.tmp')
        tmp.write_text(actual)
        tmp.replace(path)
        print(f'completed {i}/{PARTS} {logs[-1]}', flush=True)
    with ThreadPoolExecutor(jobs) as pool:
        list(pool.map(job, wanted))
    print(f'Validated {len(wanted)} of {PARTS} part files in {directory}.')


def main():
    ap = ArgumentParser(description=__doc__)
    ap.add_argument('--assemble', type=Path, help='assemble and validate a fresh run')
    ap.add_argument('--frames', action='store_true', help='recompute the frame exclusion')
    ap.add_argument('--scalar', action='store_true', help='also use direct Hamming distances')
    ap.add_argument('--verify-run', type=Path, help='check all 64 checkpoint files without rerunning')
    ap.add_argument('--run', type=Path, help='directory for replayed parts and checkpoints')
    ap.add_argument('--jobs', type=int, default=4)
    ap.add_argument('--part', type=int, choices=range(PARTS), metavar='0..63')
    ap.add_argument('--fresh', action='store_true', help='recompute even matching checkpoints')
    args = ap.parse_args()
    if args.jobs < 1 or (args.run is None and (args.part is not None or args.fresh)):
        ap.error('positive jobs required, --part and --fresh need --run')
    certificates()
    data = frames()
    if args.assemble:
        merged = assemble(args.assemble)
        target = REC/'shards.txt'
        if target.exists():
            require(target.read_text()==merged, 'refusing to replace a different proof record')
        else:
            with target.open('x') as f:
                f.write(merged)
    parts = records()
    print('Checked the 64 recorded parts. This step does not rerun the search.')
    with TemporaryDirectory() as temp:
        if args.frames or args.scalar:
            frame_replay(temp, data, args.scalar)
        if args.run:
            wanted = range(PARTS) if args.part is None else [args.part]
            replay(temp, args.run, wanted, args.jobs, parts, args.fresh)
    if args.verify_run:
        verify_run(args.verify_run, parts)


if __name__ == '__main__':
    main()
