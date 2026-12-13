//! Odd-order row symmetries of a putative ten-row detector for Q19.
//! All the computed cases have a fixed row. Normalize it to +1 and use
//! binary coordinates for the other nine rows. See Appendix D of the paper.
#![forbid(unsafe_code)]
#[path = "../../verification/parity.rs"]
mod parity;
use std::collections::{BTreeMap, BTreeSet};
use std::sync::atomic::{AtomicUsize, Ordering};

type Column = u16;
type Profile = [i64; 6];

fn rotate(c: Column) -> Column {
    ((c & 0o333) << 1) | ((c & 0o444) >> 2)
}
fn orbit(c: Column) -> [Column; 3] {
    [c, rotate(c), rotate(rotate(c))]
}

// Each digit in any sum of at most six differences is in [-6,6].
// Even two such sums can be compared exactly in radix 16.
fn pack(c: Column) -> i64 {
    (0..9).map(|j| i64::from(c >> j & 1) << (4 * j)).sum()
}
fn differences(c: Column) -> Profile {
    let [a, b, d] = orbit(c).map(pack);
    let mut p = [a - b, b - d, d - a, b - a, d - b, a - d];
    p.sort_unstable();
    p
}
fn profiles(cycles: usize) -> BTreeMap<Profile, Vec<Column>> {
    let mut by_diff = BTreeMap::<Profile, Vec<Column>>::new();
    for x in 0..1 << (3 * cycles) {
        let [a, b, c] = orbit(x);
        if a < b && a < c {
            by_diff.entry(differences(x)).or_default().push(x);
        }
    }
    by_diff
}

// Rotate the three row cycles independently, permute the cycles, flip all
// signs within selected cycles, and optionally reverse all cycles together.
fn actions(p: &[Profile], lifts: &[Vec<Column>]) -> Vec<Vec<usize>> {
    let mut group = BTreeSet::new();
    for perm in [
        [0, 1, 2],
        [0, 2, 1],
        [1, 0, 2],
        [1, 2, 0],
        [2, 0, 1],
        [2, 1, 0],
    ] {
        for rot in 0..9 {
            for flip in 0..4 {
                for step in [1, 2] {
                    let mut action = vec![];
                    for choices in lifts {
                        let mut dest = None;
                        for &x in choices {
                            let mut y = 0;
                            for j in 0..3 {
                                let shift = [rot % 3, rot / 3, 0][j];
                                for t in 0..3 {
                                    let from = 3 * perm[j] + (step * t + shift) % 3;
                                    y |= (((x >> from) ^ (flip >> j)) & 1) << (3 * j + t);
                                }
                            }
                            let i = p.binary_search(&differences(y)).unwrap();
                            if let Some(prev) = dest {
                                assert_eq!(prev, i);
                            }
                            dest = Some(i);
                        }
                        action.push(dest.unwrap());
                    }
                    assert_eq!(
                        action.iter().fold(0u64, |m, &i| m | 1 << i),
                        (1u64 << p.len()) - 1
                    );
                    group.insert(action);
                }
            }
        }
    }
    group.into_iter().collect()
}
fn canonical(ids: &[usize], group: &[Vec<usize>]) -> bool {
    let mask = ids.iter().fold(0u64, |m, &i| m | 1 << i);
    for a in group {
        let image = ids.iter().fold(0u64, |m, &i| m | 1 << a[i]);
        let changed = mask ^ image;
        if image & (changed & changed.wrapping_neg()) != 0 {
            return false;
        }
    }
    true
}

// At most one ordered difference from each orbit. The accumulated sums
// are closed under rotation and negation. Testing one difference therefore
// tests all six. A repeated profile would already give a collision.
fn select(
    p: &[Profile],
    group: &[Vec<usize>],
    ids: &mut Vec<usize>,
    sums: &mut Vec<i64>,
    counts: &mut [usize; 7],
    jobs: &mut Vec<Vec<usize>>,
) {
    let k = ids.len();
    counts[k] += 1;
    if k >= 5 {
        jobs.push(ids.clone());
    }
    if k == 6 {
        return;
    }
    let n = sums.len();
    for i in ids.last().map_or(0, |x| x + 1)..p.len() {
        ids.push(i);
        if canonical(ids, group) && !sums.contains(&p[i][0]) {
            if k < 5 {
                for d in p[i] {
                    for j in 0..n {
                        sums.push(sums[j] + d);
                    }
                }
            }
            select(p, group, ids, sums, counts, jobs);
            sums.truncate(n);
        }
        ids.pop();
    }
}

fn rows(cols: &[Column]) -> [u64; 10] {
    let mut r = [0; 10];
    r[0] = (1 << cols.len()) - 1;
    for (j, &x) in cols.iter().enumerate() {
        for i in 0..9 {
            r[i + 1] |= u64::from(x >> i & 1) << j;
        }
    }
    r
}
fn fixed(size: usize) -> Vec<Vec<Column>> {
    let f: Vec<_> = (0..512).filter(|&x| rotate(x) == x).collect();
    (0..1usize << f.len())
        .filter(|m| m.count_ones() as usize == size)
        .filter_map(|mask| {
            let s: Vec<_> = f
                .iter()
                .enumerate()
                .filter(|(j, _)| mask >> j & 1 == 1)
                .map(|(_, &x)| x)
                .collect();
            parity::collision(&rows(&s), size).is_none().then_some(s)
        })
        .collect()
}

#[derive(Clone, Copy, Default, Debug)]
struct Stats {
    lifts: u64,
    valid: u64,
    trials: u64,
    detectors: u64,
}
fn test(
    ids: &[usize],
    lifts: &[Vec<Column>],
    fixed: &[Vec<Column>],
    cols: &mut Vec<Column>,
    s: &mut Stats,
) {
    if let Some((&i, tail)) = ids.split_first() {
        for &x in &lifts[i] {
            cols.extend(orbit(x));
            test(tail, lifts, fixed, cols, s);
            cols.truncate(cols.len() - 3);
        }
        return;
    }
    s.lifts += 1;
    let n = cols.len();
    if parity::collision(&rows(cols), n).is_some() {
        return;
    }
    s.valid += 1;
    for choice in fixed {
        cols.extend(choice);
        assert_eq!(cols.len(), 19);
        s.trials += 1;
        let r = rows(cols);
        if parity::collision(&r, 19).is_none() {
            s.detectors += 1;
            println!("SURVIVOR {r:?}");
        }
        cols.truncate(n);
    }
}
// In q sign rows the normalized columns are (q-1)-bit words. Complement
// bit positions simultaneously to make one selected word zero. Discard a
// prefix only if it already has a relation, which persists under extension.
fn small(q: usize, n: usize, cols: &mut Vec<Column>) -> usize {
    if parity::collision(&rows(cols), cols.len()).is_some() {
        return 0;
    }
    if cols.len() == n {
        return 1;
    }
    let mut count = 0;
    let end = (1 << (q - 1)) - (n - cols.len()) as u16;
    for v in cols.last().unwrap() + 1..=end {
        cols.push(v);
        count += small(q, n, cols);
        cols.pop();
    }
    count
}

// One 7-cycle and three fixed rows. The moving orbits are unordered
// pairs chosen from 72. Fixed columns have identical first seven bits.
fn seven() -> (usize, usize) {
    let mut f = vec![];
    let mut orbits = vec![];
    for x in 0..512u16 {
        let mut orb = [x; 7];
        for i in 1..7 {
            let y = orb[i - 1];
            orb[i] = (y & !127) | ((y << 1) & 127) | ((y >> 6) & 1);
        }
        if orb[1] == x {
            f.push(x);
        } else if orb.iter().min() == Some(&x) {
            orbits.push(orb);
        }
    }
    assert_eq!((f.len(), orbits.len()), (8, 72));
    let mut trials = 0;
    let mut hits = 0;
    let mut cols = Vec::with_capacity(19);
    for m in 0..256usize {
        if m.count_ones() != 5 {
            continue;
        }
        cols.clear();
        cols.extend(
            f.iter()
                .enumerate()
                .filter_map(|(i, &x)| (m >> i & 1 == 1).then_some(x)),
        );
        for (i, a) in orbits.iter().enumerate() {
            for b in &orbits[..i] {
                cols.extend(a);
                cols.extend(b);
                assert_eq!(cols.len(), 19);
                trials += 1;
                if parity::collision(&rows(&cols), 19).is_none() {
                    hits += 1;
                }
                cols.truncate(5);
            }
        }
    }
    (trials, hits)
}

fn main() {
    for (q, n) in [(4, 6), (6, 9)] {
        let count = small(q, n, &mut vec![0]);
        println!("small {q}x{n} detectors={count}");
        assert_eq!(count, 0);
    }
    let (n, hits) = seven();
    println!("7-cycle trials={n} detectors={hits}");
    assert_eq!((n, hits), (143136, 0));

    let mut jobs = vec![];
    let mut lifts = vec![];
    for r in 1..=3 {
        let (p, l): (Vec<_>, Vec<_>) = profiles(r).into_iter().unzip();
        let group = if r == 3 { actions(&p, &l) } else { vec![] };
        if r == 3 {
            assert_eq!(
                (p.len(), l.iter().map(Vec::len).sum::<usize>(), group.len()),
                (57, 168, 432)
            );
        }
        let mut counts = [0; 7];
        select(
            &p,
            &group,
            &mut vec![],
            &mut vec![0],
            &mut counts,
            &mut jobs,
        );
        println!("cycles={r} symmetries={} counts={counts:?}", group.len());
        let expected = match r {
            1 => [1, 1, 0, 0, 0, 0, 0],
            2 => [1, 8, 28, 36, 0, 0, 0],
            _ => [1, 3, 18, 126, 922, 3691, 373],
        };
        assert_eq!(counts, expected);
        lifts = l;
    }
    let choices = [fixed(4), fixed(1)];
    assert_eq!((choices[0].len(), choices[1].len()), (58, 8));
    let next = AtomicUsize::new(0);
    let mut total = [Stats::default(); 2];
    std::thread::scope(|scope| {
        let mut threads = vec![];
        for _ in 0..6 {
            threads.push(scope.spawn(|| {
                let mut t = [Stats::default(); 2];
                while let Some(ids) = jobs.get(next.fetch_add(1, Ordering::Relaxed)) {
                    let k = ids.len() - 5;
                    test(
                        ids,
                        &lifts,
                        &choices[k],
                        &mut Vec::with_capacity(19),
                        &mut t[k],
                    );
                }
                t
            }));
        }
        for worker in threads {
            for (a, b) in total.iter_mut().zip(worker.join().unwrap()) {
                a.lifts += b.lifts;
                a.valid += b.valid;
                a.trials += b.trials;
                a.detectors += b.detectors;
            }
        }
    });
    for (i, t) in total.iter().enumerate() {
        println!("triples={} fixed_options={} {t:?}", 5 + i, choices[i].len());
        assert_eq!(t.detectors, 0);
        assert_eq!(
            (t.lifts, t.valid, t.trials),
            [(480992, 126984, 7365072), (62080, 0, 0)][i]
        );
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    // Independent enumeration of subset sums, including cardinality.
    fn distinct(cols: &[Column]) -> bool {
        let mut seen = BTreeSet::new();
        for bits in 0..1usize << cols.len() {
            let mut key = [0u8; 10];
            for (j, &c) in cols.iter().enumerate() {
                if bits >> j & 1 == 1 {
                    key[0] += 1;
                    for i in 0..9 {
                        key[i + 1] += (c >> i & 1) as u8;
                    }
                }
            }
            if !seen.insert(key) {
                return false;
            }
        }
        true
    }
    #[test]
    fn known_positive_and_negative() {
        assert!(small(4, 5, &mut vec![0]) > 0);
        assert_eq!(small(4, 6, &mut vec![0]), 0);
        let mut outcomes = [0; 2];
        for a in 1..7 {
            for b in 1..32 {
                let mut cols = vec![0];
                cols.extend(orbit(a));
                cols.extend(orbit(b));
                let ok = distinct(&cols);
                assert_eq!(ok, parity::collision(&rows(&cols), cols.len()).is_none());
                outcomes[ok as usize] += 1;
            }
        }
        assert!(outcomes.iter().all(|&n| n > 0));
    }

    #[test]
    fn differences_and_lifts() {
        let p = profiles(3);
        let mut covered = BTreeSet::new();
        for (d, orbs) in p {
            for x in orbs {
                for y in orbit(x) {
                    assert_eq!(differences(y), d);
                    assert!(covered.insert(y));
                }
            }
        }
        assert_eq!(covered.len(), 504);
        for x in 0..512 {
            assert_eq!(covered.contains(&x), x != rotate(x));
        }
    }
    #[test]
    fn direct_small_orbit_test() {
        let p: Vec<_> = profiles(2).into_keys().collect();
        let mut counts = [0; 9];
        fn search(rest: &[Profile], sum: i64, used: bool) -> bool {
            let Some((first, tail)) = rest.split_first() else {
                return used && sum == 0;
            };
            search(tail, sum, used) || first.iter().any(|&v| search(tail, sum + v, true))
        }
        for mask in 0..256 {
            let selected: Vec<_> = p
                .iter()
                .enumerate()
                .filter_map(|(j, &d)| (mask >> j & 1 == 1).then_some(d))
                .collect();
            if !search(&selected, 0, false) {
                counts[selected.len()] += 1;
            }
        }
        assert_eq!(counts, [1, 8, 28, 36, 0, 0, 0, 0, 0]);
    }
}
