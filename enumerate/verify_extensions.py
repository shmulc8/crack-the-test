#!/usr/bin/env python3
"""Independent confirmation route for "no 8x14 detecting matrix exists".

Logic, different from the depth-14 search: deleting any column from an 8x14
detecting matrix leaves an 8x13 detecting matrix (a subset of a set with
distinct subset sums still has distinct subset sums). So if EVERY 8x13
detecting matrix — up to symmetry — admits no 14th column, no 8x14 exists.

This script takes a classification produced by
    enum3 8 13 --maxsol <big> --canondepth 13
(one "SOLUTION #k: types ..." line per isomorphism class), rebuilds each class
from scratch, re-verifies that it really is detecting, then tries all 2^(q-1)
column types as a 14th column.

Sharing no code with the C search, this checks detectingness and extensions
using independent arithmetic on the supplied representatives. It cannot
detect classes omitted by the C search or its pruning. The
``--expect-complete`` count is only a consistency check; it does not establish
that the supplied representatives cover every class. A nonexistence claim
therefore remains conditional on an independently established classification.

usage: verify_extensions.py <classification.log> [q] [n]
"""
import argparse, re

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("classification_log")
parser.add_argument("q", nargs="?", type=int, default=8)
parser.add_argument("n", nargs="?", type=int, default=13)
parser.add_argument("--expect-complete", type=int, metavar="COUNT",
                    help="check the supplied count; completeness must be established externally")
args = parser.parse_args()
LOG = args.classification_log
q, n = args.q, args.n
if q < 2 or n < 1 or args.expect_complete is not None and args.expect_complete < 1:
    parser.error("q, n, and --expect-complete must be positive")
NT = 1 << (q - 1)

def col(t):
    """column type index -> the +/-1 column vector (first entry +1)"""
    return (1,) + tuple(-1 if (t >> j) & 1 else 1 for j in range(q - 1))

def subset_sums(types):
    """all subset sums, as a set of tuples; returns None if any collision"""
    sums = {(0,) * q}
    for t in types:
        c = col(t)
        new = set()
        for s in sums:
            v = tuple(a + b for a, b in zip(s, c))
            if v in sums or v in new:
                return None                 # collision => not detecting
            new.add(v)
        sums |= new
    return sums

classes = []
with open(LOG) as stream:
    for line in stream:
        line = line.rstrip()
        m = re.match(r"SOLUTION #\d+: types\b(.*)$", line)
        if line.startswith("SOLUTION") and m is None:
            raise SystemExit(f"malformed solution line: {line}")
        if m:
            raw_types = m.group(1).split()
            if not raw_types or any(not re.fullmatch(r"\d+", token) for token in raw_types):
                raise SystemExit(f"malformed solution line: {line}")
            classes.append([int(x) for x in raw_types])

print(f"read {len(classes)} classes of {q}x{n} from {LOG}")
if not classes:
    raise SystemExit("no solution classes found")
if args.expect_complete is not None and len(classes) != args.expect_complete:
    raise SystemExit(f"expected {args.expect_complete} classes, got {len(classes)}")
if len({tuple(cls) for cls in classes}) != len(classes):
    raise SystemExit("duplicate class representatives found; classification is malformed")
bad_class, extendable, checked = 0, [], 0
for i, cls in enumerate(classes):
    if len(cls) != n:
        print(f"  class {i}: wrong size {len(cls)}"); bad_class += 1; continue
    if any(t < 0 or t >= NT for t in cls):
        print(f"  class {i}: column type outside 0..{NT - 1}: {cls}"); bad_class += 1; continue
    if cls != sorted(cls):
        print(f"  class {i}: column types are not sorted: {cls}"); bad_class += 1; continue
    if len(set(cls)) != len(cls):
        print(f"  class {i}: repeated column type: {cls}"); bad_class += 1; continue
    sums = subset_sums(cls)
    if sums is None:
        print(f"  *** class {i} {cls} is NOT detecting — C search is wrong ***")
        bad_class += 1
        continue
    if len(sums) != (1 << n):
        print(f"  *** class {i}: {len(sums)} sums, expected {1<<n} ***")
        bad_class += 1
        continue
    checked += 1
    for t in range(NT):
        if t in cls:
            continue
        c = col(t)
        shifted = {tuple(a + b for a, b in zip(s, c)) for s in sums}
        if not (shifted & sums):
            extendable.append((i, cls, t))
    if (i + 1) % 25 == 0:
        print(f"  ...{i+1}/{len(classes)} classes checked, {len(extendable)} extendable so far", flush=True)

print()
print(f"classes verified as genuine {q}x{n} detecting matrices: {checked}/{len(classes)}")
print(f"malformed / non-detecting classes: {bad_class}")
print(f"classes admitting a {n+1}-th column: {len(extendable)}")
if extendable:
    for i, cls, t in extendable[:5]:
        print(f"  EXTENDS: class {i} {cls} + type {t}")
    print(f"EXTENSION FOUND: a {q}x{n+1} detecting matrix exists; the supplied classes are not all extension-maximal")
    raise SystemExit(1)
elif bad_class:
    raise SystemExit(1)
elif args.expect_complete is not None:
    print(f"CONDITIONAL PASS: all {checked} supplied classes are extension-maximal; "
          f"NO {q}x{n+1} follows only if an external source proves these are all classes")
else:
    print(f"SAMPLE PASS: all {checked} supplied classes are extension-maximal; this is not an exhaustive proof")
