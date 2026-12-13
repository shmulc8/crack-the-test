//! Compare the enumerated 8×13 solutions to McKay's seven-bit sets.
use std::{collections::HashSet, env, fs};

// Each coordinate has a permutation-invariant signature: the histogram
// of Hamming weights of words containing it. Counts are at most 12, so
// four bits suffice. Sort by signature, trying all orders within ties.
// Minimize the 128-bit characteristic vector over exactly these orders.
fn canon(s: &[u8]) -> u128 {
    assert_eq!(s.len(), 12);
    let mut coords = [(0u32, 0u8); 7];
    for (i, p) in coords.iter_mut().enumerate() {
        p.1 = 1 << i;
        for &x in s {
            if x & p.1 != 0 {
                p.0 += 1 << (4 * (x.count_ones() - 1));
            }
        }
    }
    coords.sort_unstable();
    fn visit(c: &mut [(u32, u8); 7], mut k: usize, s: &[u8]) -> u128 {
        while k < 6 && c[k].0 != c[k + 1].0 {
            k += 1;
        }
        if k >= 6 {
            let mut mask = 0u128;
            for &x in s {
                let mut y = 0u8;
                for (j, &(_, bit)) in c.iter().enumerate() {
                    y |= u8::from(x & bit != 0) << j;
                }
                mask |= 1u128 << y;
            }
            return mask;
        }
        let mut best = u128::MAX;
        for j in k..7 {
            if c[j].0 != c[k].0 {
                break;
            }
            c.swap(k, j);
            best = best.min(visit(c, k + 1, s));
            c.swap(k, j);
        }
        best
    }
    visit(&mut coords, 0, s)
}

fn records(path: &str, solutions: bool) -> Vec<Vec<u8>> {
    let mut out = Vec::new();
    for l in fs::read_to_string(path).unwrap().lines() {
        let fields = if solutions {
            if !l.starts_with("SOLUTION #") {
                continue;
            }
            l.split_once("types").expect("missing types").1
        } else {
            l
        };
        let mut s: Vec<u8> = fields
            .split_whitespace()
            .map(|x| x.parse().unwrap())
            .collect();
        assert_eq!(s.len(), if solutions { 13 } else { 12 });
        s.sort_unstable();
        assert!(s.last().unwrap() < &128 && s.windows(2).all(|w| w[0] < w[1]));
        out.push(s);
    }
    out
}
// Five bits per coordinate suffice for every subset sum. The extra
// cardinality coordinate is used ONLY for the balanced sign problem.
fn distinct(cols: &[u8], balanced: bool) -> bool {
    let mut sums = Vec::with_capacity(1 << cols.len());
    sums.push(0u64);
    for &c in cols {
        let mut v = u64::from(balanced);
        for j in 0..7 {
            v |= u64::from((c >> j) & 1) << (5 * (j + 1));
        }
        for i in 0..sums.len() {
            sums.push(sums[i] + v);
        }
    }
    sums.sort_unstable();
    sums.windows(2).all(|w| w[0] != w[1])
}
fn main() {
    let args: Vec<_> = env::args().collect();
    let mode = args.get(1).map(String::as_str).unwrap_or("");
    assert!(
        matches!(
            (mode, args.len()),
            ("thm", 3) | ("all" | "reconcile" | "checkdiff", 4)
        ),
        "usage: crossvalidate thm MCKAY or crossvalidate all|reconcile|checkdiff MCKAY SOLUTIONS"
    );
    let mc = records(&args[2], false);
    assert_eq!(mc.len(), 118485);
    if mode == "thm" || mode == "all" {
        let pass = mc
            .iter()
            .filter(|s| {
                let mut t = s.to_vec();
                t.push(0);
                distinct(&t, true)
            })
            .count();
        println!(
            "McKay sets={} valid augmented={} failed={}",
            mc.len(),
            pass,
            mc.len() - pass
        );
        assert_eq!(pass, mc.len());
        if mode == "thm" {
            return;
        }
    }
    let reference: HashSet<_> = mc.iter().map(|s| canon(s)).collect();
    assert_eq!(reference.len(), 118485);
    let rs = records(&args[3], true);
    assert_eq!(rs.len(), 108865);
    let mut derived = HashSet::new();
    let mut outside = 0;
    for t in &rs {
        for &pivot in t {
            let d: Vec<_> = t
                .iter()
                .filter(|&&v| v != pivot)
                .map(|&v| v ^ pivot)
                .collect();
            let m = canon(&d);
            derived.insert(m);
            if !reference.contains(&m) {
                outside += 1;
            }
        }
    }
    let both = derived.intersection(&reference).count();
    println!(
        "solutions={} derived={} distinct={} both={} McKay-only={} ours-only={}",
        rs.len(),
        rs.len() * 13,
        derived.len(),
        both,
        reference.len() - both,
        derived.len() - both
    );
    assert_eq!((derived.len(), both, outside), (195086, 118485, 551396));
    if mode != "reconcile" {
        let mut bad = 0;
        for &m in derived.difference(&reference) {
            let s: Vec<u8> = (0..128).filter(|&x| m & (1u128 << x) != 0).collect();
            if distinct(&s, false) {
                bad += 1;
            }
        }
        println!(
            "extra with multiplicity={outside} distinct={} unexpectedly dissociated={bad}",
            derived.len() - both
        );
        assert_eq!(bad, 0);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn all_coordinate_orders() {
        let s = [1, 2, 4, 7, 8, 16, 41, 62, 74, 93, 100, 115];
        let base = canon(&s);
        fn orders(mut order: [u8; 7], i: usize, s: &[u8], base: u128) {
            if i == 7 {
                let image: Vec<_> = s
                    .iter()
                    .map(|x| order.iter().fold(0u8, |acc, b| (acc << 1) | ((x >> b) & 1)))
                    .collect();
                assert_eq!(canon(&image), base);
                return;
            }
            for j in i..7 {
                order.swap(i, j);
                orders(order, i + 1, s, base);
                order.swap(i, j);
            }
        }
        orders([0, 1, 2, 3, 4, 5, 6], 0, &s, base);
        let mut changed = s;
        changed[0] = 127;
        assert_ne!(base, canon(&changed));
    }
    #[test]
    fn equal_sums_can_have_different_sizes() {
        assert!(distinct(&[1, 2, 3], true));
        assert!(!distinct(&[1, 2, 3], false));
        assert!(!distinct(&[0, 1, 2, 3], true));
    }
}
