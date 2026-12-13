//! Two restricted searches on Q19. The shared prefix enumeration works
//! on mutually orthogonal length-20 rows before any coordinate is deleted.
#![forbid(unsafe_code)]
#[path = "../../verification/parity.rs"]
mod parity;
use std::collections::BTreeSet;
const FULL: u32 = (1 << 20) - 1;
type Words = [u8; 20];
fn arrange(k: usize) -> Vec<[u8; 64]> {
    fn go(p: &mut [usize], i: usize, out: &mut Vec<[u8; 64]>) {
        if i == p.len() {
            let mut tab = [0; 64];
            for x in 0..(1 << p.len()) {
                let y = p.iter().fold(0, |y, &b| 2 * y + ((x >> b) & 1));
                tab[x] = y.min(((1 << p.len()) - 1) ^ y) as u8;
            }
            out.push(tab);
            return;
        }
        for j in i..p.len() {
            p.swap(i, j);
            go(p, i + 1, out);
            p.swap(i, j);
        }
    }
    let mut out = vec![];
    go(&mut (0..k).collect::<Vec<_>>(), 0, &mut out);
    out
}
// Permute rows, orient each column to have leading bit zero, and
// translate a column to zero by row flips. Try every possible anchor.
fn canon(w: &Words, perms: &[[u8; 64]]) -> Words {
    let mut best = [255; 20];
    for p in perms {
        let mapped = w.map(|x| p[x as usize]);
        for i in 0..20 {
            if i > 0 && w[i] == w[i - 1] {
                continue;
            }
            let mut t = mapped.map(|x| x ^ mapped[i]);
            t.sort_unstable();
            best = best.min(t);
        }
    }
    best
}
fn rows(w: &Words, k: usize) -> Vec<u32> {
    let mut r = vec![0; k];
    for (j, &x) in w.iter().enumerate() {
        for i in 0..k {
            r[i] |= (((x >> i) & 1) as u32) << j;
        }
    }
    r
}
fn ok(a: u32, b: u32) -> bool {
    (a ^ b).count_ones() == 10
}
fn prefixes(s: &[u32]) -> BTreeSet<Words> {
    let mut curr = BTreeSet::from([[0u8; 20]]);
    for k in 2..=6 {
        let mut temp = BTreeSet::new();
        for w in &curr {
            let r = rows(w, k - 1);
            for &v in s {
                if r.iter().all(|&x| ok(x, v)) {
                    let mut y = *w;
                    for j in 0..20 {
                        y[j] = 2 * y[j] + ((v >> j) & 1) as u8;
                    }
                    y.sort_unstable();
                    temp.insert(y);
                }
            }
        }
        let p = arrange(k);
        curr = temp.iter().map(|w| canon(w, &p)).collect();
        eprintln!("k={k} raw={} classes={}", temp.len(), curr.len());
    }
    curr
}

// Enumerate balanced relations of the first six rows, ordered by support.
fn differences(r: &[u32], upto: u32) -> Vec<(u32, u32)> {
    let mut out = Vec::new();
    for weight in 1..=upto {
        let mut sets = std::collections::HashMap::<u32, Vec<u32>>::new();
        for x in (1..=FULL).filter(|x| x.count_ones() == weight) {
            let signature = r
                .iter()
                .fold(0u32, |s, &row| s * 16 + (row & x).count_ones());
            let bucket = sets.entry(signature).or_default();
            for &y in bucket.iter() {
                if x & y == 0 {
                    out.push((x, y))
                }
            }
            bucket.push(x);
        }
    }
    out
}
fn masks(a: &[u32], rel: &[(u32, u32)]) -> Vec<Vec<u64>> {
    a.iter()
        .map(|&v| {
            let mut m = vec![0; rel.len().div_ceil(64)];
            for (i, &(x, y)) in rel.iter().enumerate() {
                if (x & v).count_ones() == (y & v).count_ones() {
                    m[i / 64] |= 1u64 << (i % 64);
                }
            }
            m
        })
        .collect()
}
fn analyze(w: &Words, s: &[u32]) -> [u64; 5] {
    let r = rows(w, 6);
    let a: Vec<_> = s
        .iter()
        .copied()
        .filter(|&v| r.iter().all(|&x| ok(x, v)))
        .collect();
    let mut stats = [1, a.len() as u64, 0, 0, 0];
    let rel = differences(&r, 5);
    let mask = masks(&a, &rel);
    let mut max_support = 0;
    let mut example = None;

    let mut subtotal = [0u64; 11];
    let mut frontier = Vec::new();
    let adj: Vec<Vec<usize>> = (0..a.len())
        .map(|i| (0..i).filter(|&j| ok(a[i], a[j])).collect())
        .collect();
    for (i, l) in adj.iter().enumerate() {
        stats[2] += l.len() as u64;
        for &j in l {
            for &h in &adj[j] {
                if !ok(a[i], a[h]) {
                    continue;
                }
                stats[3] += 1;
                frontier.clear();
                for b in 0..mask[0].len() {
                    let w = mask[i][b] & mask[j][b] & mask[h][b];
                    if w != 0 {
                        frontier.push((b, w));
                    }
                }
                for &g in &adj[h] {
                    if !ok(a[i], a[g]) || !ok(a[j], a[g]) {
                        continue;
                    }
                    stats[4] += 1;
                    let mut need = FULL;
                    'scan: for &(b, m) in &frontier {
                        let mut z = m & mask[g][b];
                        while z != 0 {
                            let (x, y) = rel[64 * b + z.trailing_zeros() as usize];
                            z &= z - 1;
                            let t = x | y;
                            let sites = need & !t;
                            if sites != 0 {
                                let weight = t.count_ones();
                                subtotal[weight as usize] += sites.count_ones() as u64;
                                if weight > max_support {
                                    max_support = weight;
                                    example = Some((
                                        r.clone(),
                                        [a[i], a[j], a[h], a[g]],
                                        sites.trailing_zeros(),
                                    ));
                                }
                                need &= t;
                                if need == 0 {
                                    break 'scan;
                                }
                            }
                        }
                    }
                    assert_eq!(
                        need,
                        0,
                        "uncovered puncture in {r:?} + {:?}",
                        [a[i], a[j], a[h], a[g]]
                    );
                }
            }
        }
    }
    assert_eq!(subtotal.iter().sum::<u64>(), 20 * stats[4]);
    assert_eq!(max_support, 10);
    println!("support counts={subtotal:?} example={example:?}");
    stats
}
fn normalize(r: &[u32]) -> [u16; 20] {
    // Odd height. Make the pivot column positive and orient all other
    // columns with a majority of positives. Impose a deterministic order
    // on rows, allowing equivalent arrays to survive when there are ties.
    let n = r.len();
    assert!(n % 2 == 1);
    let all = (1u16 << n) - 1;
    let mut cols = [0u16; 20];
    for (i, &v) in r.iter().enumerate() {
        for j in 0..20 {
            cols[j] |= (((v >> j) & 1) as u16) << i;
        }
    }
    let mut best = [u16::MAX; 20];
    for j in 0..20 {
        let c = cols.map(|x| {
            let t = x ^ cols[j];
            if t.count_ones() * 2 > n as u32 {
                t ^ all
            } else {
                t
            }
        });
        let mut ord = [(0u64, 0usize); 9];
        for i in 0..n {
            ord[i].1 = i;
            for x in c {
                if x & (1 << i) != 0 {
                    ord[i].0 += 1u64 << (5 * x.count_ones());
                }
            }
        }
        ord[..n].sort_unstable();
        let mut u = c.map(|x| {
            ord[..n]
                .iter()
                .fold(0u16, |v, &(_, i)| 2 * v + ((x >> i) & 1))
        });
        u.sort_unstable();
        best = best.min(u);
    }
    best
}
fn decode(w: &[u16; 20], k: usize) -> Vec<u32> {
    let mut r = vec![0; k];
    for j in 0..20 {
        for i in 0..k {
            r[i] |= (((w[j] >> i) & 1) as u32) << j;
        }
    }
    let p = r[0];
    for x in &mut r {
        *x ^= p;
    }
    r
}
fn nine_rows(bases: &BTreeSet<Words>, s: &[u32]) -> Vec<Vec<u32>> {
    let mut seven = BTreeSet::new();
    for w in bases {
        let mut r = rows(w, 6);
        for &v in s {
            if r.iter().all(|&x| ok(x, v)) {
                r.push(v);
                seven.insert(normalize(&r));
                r.pop();
            }
        }
    }
    eprintln!("seven={}", seven.len());
    let mut nine = BTreeSet::new();
    let mut pairs = 0;
    for w in &seven {
        let mut r = decode(w, 7);
        let a: Vec<_> = s
            .iter()
            .copied()
            .filter(|&v| r.iter().all(|&x| ok(x, v)))
            .collect();
        for (i, &x) in a.iter().enumerate() {
            for &y in &a[..i] {
                if !ok(x, y) {
                    continue;
                }
                pairs += 1;
                r.extend([x, y]);
                nine.insert(normalize(&r));
                r.truncate(7);
            }
        }
    }
    eprintln!("pairs={pairs} nine={}", nine.len());

    assert_eq!((seven.len(), pairs, nine.len()), (408, 712866, 90398));
    nine.iter().map(|w| decode(w, 9)).collect()
}

// Split the free 18 bits into 12 high bits and 6 low bits. Each
// surviving high part carries a bitset of the possible low parts.
fn extension(rows: &[u64], n: usize) -> Option<u64> {
    assert_eq!(rows[0], (1 << n) - 1);
    let mut live: Vec<_> = (0..1u64 << (n - 7)).map(|h| (h << 6, u64::MAX)).collect();
    parity::visit(rows, n, |a, b| {
        assert_eq!(a.count_ones(), b.count_ones());
        let mut ties = [0u64; 13];
        for l in 0..64u64 {
            let delta = 6 + (b & l).count_ones() - (a & l).count_ones();
            ties[delta as usize] |= 1 << l;
        }
        live.retain_mut(|(h, bits)| {
            let index = 6 + (*h & a).count_ones() as i32 - (*h & b).count_ones() as i32;
            if (0..13).contains(&index) {
                *bits &= !ties[index as usize];
            }
            *bits != 0
        });
        !live.is_empty()
    });
    live.first()
        .map(|&(h, bits)| h | bits.trailing_zeros() as u64)
}

fn check(rows: &[u32]) {
    assert_eq!(rows[0], 0);
    assert!(rows
        .iter()
        .enumerate()
        .all(|(i, &x)| rows[..i].iter().all(|&y| ok(x, y))));
    for j in 0..20 {
        let lo = (1u32 << j) - 1;
        let mut fixed: Vec<_> = rows
            .iter()
            .map(|&x| ((x & lo) | ((x >> 1) & !lo)) as u64)
            .collect();
        // Row zero is the all-positive sign row. In binary coordinates
        // this is the weight measurement, not a zero measurement.
        fixed[0] = (1 << 19) - 1;
        if let Some(r) = extension(&fixed, 19) {
            fixed.push(r);
            assert!(parity::collision(&fixed, 19).is_none());
            panic!("surviving tenth row: {rows:?} delete={j} add={r}");
        }
    }
}

fn main() {
    let s: Vec<_> = (0..=FULL / 2).filter(|m| m.count_ones() == 10).collect();
    let bases = prefixes(&s);
    assert_eq!(bases.len(), 8);
    match std::env::args().nth(1).as_deref() {
        Some("ten") => {
            let mut total = [0; 5];
            for w in bases {
                let t = analyze(&w, &s);
                for j in 0..5 {
                    total[j] += t[j];
                }
            }
            assert_eq!(total, [8, 2828, 152788, 1756896, 6199568]);
            println!(
                "prefixes={total:?} punctures={} maximum shortest support=10",
                20 * total[4]
            );
        }
        Some("nine") => {
            let all = nine_rows(&bases, &s);
            std::thread::scope(|scope| {
                for chunk in all.chunks(all.len().div_ceil(8)) {
                    scope.spawn(move || {
                        for r in chunk {
                            check(r)
                        }
                    });
                }
            });
            println!(
                "bases={} punctures={} extensions=0",
                all.len(),
                20 * all.len()
            );
        }
        _ => panic!("expected nine or ten"),
    }
}

#[test]
fn agrees_with_scalar() {
    // Rows of a binary detector with a weight row. Remove the last
    // measurement and compare both outcomes against direct enumeration.
    for n in 7..=12 {
        let mut rows = vec![(1u64 << n) - 1];
        for k in 0..n - 1 {
            let direct = (0..1u64 << (n - 1)).find(|&x| {
                let mut fixed = rows.clone();
                fixed.push(x);
                parity::collision(&fixed, n).is_none()
            });
            assert_eq!(extension(&rows, n), direct);
            rows.push(1 << k);
        }
    }
}
