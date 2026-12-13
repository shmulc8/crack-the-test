//! Safe Rust replay of the three five-frame checks.
//!
//! The modes intentionally share parsing, Hamming weights, frame kernels and
//! compatibility checks.  `complete` uses relation masks, `cost` scores the
//! same masks by support, and `scalar` independently checks Hamming ties.
use std::cmp::min;
use std::collections::HashMap;
use std::io::{self, Read};

type Frame = [usize; 5];
#[derive(Clone, Copy)]
struct Relation {
    p: usize,
    n: usize,
}
#[derive(Default)]
struct Stats {
    rows: u64,
    pairs: u64,
    triples: u64,
    direct: u64,
    found: u64,
}

fn weights() -> Vec<u8> {
    (0..65536).map(|x| (x as u32).count_ones() as u8).collect()
}
fn compatible(w: &[u8], x: usize, y: usize) -> bool {
    let d = w[x ^ y];
    (7..=9).contains(&d)
}
fn kills(w: &[u8], x: usize, r: Relation) -> bool {
    w[x & r.p] == w[x & r.n]
}
fn sixths(input: &str) -> Vec<(Frame, usize)> {
    input
        .lines()
        .filter(|l| !l.trim().is_empty())
        .map(|line| {
            let a: Vec<usize> = line
                .split(',')
                .map(|x| x.trim().parse().expect("bad row"))
                .collect();
            assert!(a.len() == 6 && a.iter().all(|&x| x < 65536), "bad row");
            ([a[0], a[1], a[2], a[3], a[4]], a[5])
        })
        .collect()
}
fn kernel(w: &[u8], f: Frame) -> Vec<Relation> {
    assert_eq!(f[0], 65535, "need constant first row");
    let mut v = Vec::new();
    for a in 1..65536 {
        let rest = 65535 ^ a;
        let mut b = rest;
        while b > a {
            if w[a] == w[b] {
                let z = Relation { p: a, n: b };
                if (1..5).all(|i| kills(w, f[i], z)) {
                    v.push(z)
                }
            }
            b = (b - 1) & rest;
        }
    }
    v
}
fn rows(w: &[u8], f: Frame, sixth: usize) -> Vec<usize> {
    (0..32768)
        .filter(|&x| compatible(w, x, sixth) && f.iter().all(|&y| compatible(w, x, y)))
        .collect()
}
fn masks(w: &[u8], rs: &[usize], rel: &[Relation], blocks: usize) -> Vec<Vec<u64>> {
    let len = min(rel.len(), 64 * blocks);
    rs.iter()
        .map(|&x| {
            let mut m = vec![0u64; blocks];
            for (j, &z) in rel[..len].iter().enumerate() {
                if kills(w, x, z) {
                    m[j / 64] |= 1u64 << (j % 64)
                }
            }
            m
        })
        .collect()
}
fn masks_opt(w: &[u8], rs: &[usize], rel: &[Option<Relation>], blocks: usize) -> Vec<Vec<u64>> {
    rs.iter()
        .map(|&x| {
            let mut m = vec![0u64; blocks];
            for (j, z) in rel.iter().enumerate() {
                if let Some(z) = z {
                    if kills(w, x, *z) {
                        m[j / 64] |= 1u64 << (j % 64)
                    }
                }
            }
            m
        })
        .collect()
}
fn complete(input: &str, w: &[u8]) {
    let mut cache: HashMap<Frame, Vec<Relation>> = HashMap::new();
    let mut out = Stats::default();
    let mut count = 0;
    for (f, sixth) in sixths(input) {
        count += 1;
        assert!(f.iter().all(|&x| x < 65536));
        for i in 0..5 {
            for j in 0..i {
                assert_eq!(w[f[i] ^ f[j]], 8, "bad frame")
            }
        }
        let rel = cache.entry(f).or_insert_with(|| kernel(w, f)).clone();
        assert!(f.iter().all(|&x| compatible(w, sixth, x)), "bad sixth");
        let v: Vec<Relation> = rel
            .iter()
            .copied()
            .filter(|&z| kills(w, sixth, z))
            .collect();
        let rs = rows(w, f, sixth);
        let n = rs.len();
        let bad = masks(w, &rs, &v, 16);
        let mut adj = vec![Vec::new(); n];
        for i in 0..n {
            for j in 0..i {
                if compatible(w, rs[i], rs[j]) {
                    adj[i].push(j)
                }
            }
        }
        out.rows += n as u64;
        for i in 0..n {
            for &j in &adj[i] {
                out.pairs += 1;
                let both: Vec<u64> = bad[i].iter().zip(&bad[j]).map(|(a, b)| a & b).collect();
                for &k in &adj[j] {
                    if !compatible(w, rs[i], rs[k]) {
                        continue;
                    }
                    out.triples += 1;
                    if (0..16).any(|l| both[l] & bad[k][l] != 0) {
                        continue;
                    }
                    out.direct += 1;
                    let hit = (v.len() > 1024)
                        && v[1024..].iter().any(|&z| {
                            kills(w, rs[i], z) && kills(w, rs[j], z) && kills(w, rs[k], z)
                        });
                    if !hit {
                        out.found += 1;
                        println!(
                            "WITNESS {} {} {} {} {} {} {} {} {}",
                            f[0], f[1], f[2], f[3], f[4], sixth, rs[i], rs[j], rs[k]
                        );
                    }
                }
            }
        }
    }
    println!(
        "frames={} sixth={} rows={} pairs={} triples={} direct={} found={}",
        cache.len(),
        count,
        out.rows,
        out.pairs,
        out.triples,
        out.direct,
        out.found
    );
    assert!(count == 41 && out.triples == 467587134 && out.found == 0);
}
fn cost(input: &str, w: &[u8]) {
    let mut cache: HashMap<Frame, Vec<Relation>> = HashMap::new();
    let mut out = Stats::default();
    let mut count = 0;
    let mut best = 100000u32;
    let mut wins = 0u32;
    let mut longest = 0usize;
    let mut witness = [0usize; 9];
    for (f, sixth) in sixths(input) {
        count += 1;
        let rel = cache.entry(f).or_insert_with(|| kernel(w, f)).clone();
        let mut v: Vec<Relation> = rel
            .iter()
            .copied()
            .filter(|&z| kills(w, sixth, z) && (1..=8).contains(&(w[z.p] as usize)))
            .collect();
        v.sort_by_key(|z| w[z.p] as usize);
        let mut padded = Vec::<Option<Relation>>::new();
        let mut costs = Vec::<u32>::new();
        for k in 1..=8 {
            let group: Vec<Relation> = v.iter().copied().filter(|z| w[z.p] as usize == k).collect();
            for chunk in group.chunks(64) {
                costs.push(1u32 << (16 - 2 * k));
                padded.extend(chunk.iter().copied().map(Some));
                while padded.len() % 64 != 0 {
                    padded.push(None);
                }
            }
        }
        let len = costs.len();
        let rs = rows(w, f, sixth);
        let n = rs.len();
        let bad = masks_opt(w, &rs, &padded, 1024);
        let mut adj = vec![Vec::new(); n];
        for i in 0..n {
            for j in 0..i {
                if compatible(w, rs[i], rs[j]) {
                    adj[i].push(j)
                }
            }
        }
        out.rows += n as u64;
        for i in 0..n {
            for &j in &adj[i] {
                out.pairs += 1;
                let both: Vec<u64> = bad[i].iter().zip(&bad[j]).map(|(a, b)| a & b).collect();
                for &k in &adj[j] {
                    if !compatible(w, rs[i], rs[k]) {
                        continue;
                    }
                    out.triples += 1;
                    let mut score = 0u32;
                    let mut support = 0;
                    for l in 0..len {
                        if score > best {
                            break;
                        }
                        let c = both[l] & bad[k][l];
                        if c != 0 {
                            if score == 0 {
                                support = 16 - (costs[l].trailing_zeros() as usize)
                            }
                            score += costs[l] * c.count_ones();
                        }
                    }
                    assert!(score != 0, "possible detector");
                    longest = longest.max(support);
                    if score > best {
                        continue;
                    }
                    if score == best {
                        wins += 1;
                        continue;
                    }
                    best = score;
                    wins = 1;
                    witness = [f[0], f[1], f[2], f[3], f[4], sixth, rs[i], rs[j], rs[k]];
                }
            }
        }
    }
    println!(
        "frames={} sixth={} rows={} pairs={} triples={}",
        cache.len(),
        count,
        out.rows,
        out.pairs,
        out.triples
    );
    println!(
        "best={} equal={} max_shortest_support={}",
        best, wins, longest
    );
    print!("witness");
    for x in witness {
        print!(" {}", x)
    }
    println!();
}
fn delta(x: usize, y: usize) -> i32 {
    (x ^ y).count_ones() as i32
}
fn scalar(input: &str) {
    let mut count = 0u32;
    let mut total = 0u64;
    let mut unresolved = 0u64;
    for (f, sixth) in sixths(input) {
        count += 1;
        // Use every fixed row, including the orbit representative.
        let prefix = [f[0], f[1], f[2], f[3], f[4], sixth];
        let mut answers: Vec<(u32, usize)> = (0..65536)
            .map(|z| {
                (
                    prefix
                        .iter()
                        .fold(0u32, |k, &r| 17 * k + delta(z, r) as u32),
                    z,
                )
            })
            .collect();
        answers.sort_unstable();
        let mut equal = Vec::new();
        for i in 0..answers.len() {
            for j in i + 1..answers.len() {
                if answers[i].0 != answers[j].0 {
                    break;
                }
                equal.push((answers[i].1, answers[j].1));
            }
        }
        let cand: Vec<usize> = (0..65536)
            .step_by(2)
            .filter(|&x| prefix.iter().all(|&r| (delta(x, r) - 8).abs() <= 1))
            .collect();
        for &x in &cand {
            let seven: Vec<_> = equal
                .iter()
                .copied()
                .filter(|&(a, b)| delta(a, x) == delta(b, x))
                .collect();
            for &y in &cand {
                if y <= x || !((delta(x, y) - 8).abs() <= 1) {
                    continue;
                }
                let eight: Vec<_> = seven
                    .iter()
                    .copied()
                    .filter(|&(a, b)| delta(a, y) == delta(b, y))
                    .take(64)
                    .collect();
                for &z in &cand {
                    if z <= y || !((delta(x, z) - 8).abs() <= 1) || !((delta(y, z) - 8).abs() <= 1)
                    {
                        continue;
                    }
                    total += 1;
                    let hit = eight.iter().any(|&(a, b)| delta(a, z) == delta(b, z))
                        || seven.iter().any(|&(a, b)| {
                            delta(a, y) == delta(b, y) && delta(a, z) == delta(b, z)
                        });
                    if !hit {
                        unresolved += 1
                    }
                }
            }
        }
        eprintln!(
            "prefixes={} triples={} detectors={}",
            count, total, unresolved
        )
    }
    assert!(count == 41 && total == 467587134 && unresolved == 0);
    println!("Direct Hamming check passed for all {} triples.", total);
}
fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input).unwrap();
    // The driver regenerates this list by orbit enumeration before
    // compiling. Reject partial, reordered or repeated input even in raw mode.
    assert_eq!(
        input.trim(),
        include_str!("six.csv").trim(),
        "wrong frame list"
    );
    let w = weights();
    match std::env::args().nth(1).as_deref() {
        Some("complete") => complete(&input, &w),
        Some("cost") => cost(&input, &w),
        Some("scalar") => scalar(&input),
        _ => panic!("usage: frames complete|cost|scalar"),
    }
}
