//! Test three-column extensions after adding a row. Each Term indexes
//! an old signed sum by its support and subset of negative coefficients.
use std::io::{self, Read};

#[derive(Clone, Copy)]
struct Term {
    support: u16,
    neg: u16,
}
fn code(v: &[i32; 9], odd: usize) -> Option<usize> {
    let mut k = 0usize;
    for &x in v {
        if !(-3..=3).contains(&x) {
            return None;
        }
        k = k * 4 + ((x + 2 + odd as i32) / 2) as usize;
    }
    Some(k)
}
fn gen(
    i: usize,
    x: &mut [i32; 9],
    s: usize,
    neg: usize,
    base: &[[i32; 9]; 15],
    bins: &mut [Vec<Term>],
) {
    if i == 15 {
        let odd = s.count_ones() as usize & 1;
        if let Some(k) = code(x, odd) {
            bins[odd * 262144 + k].push(Term {
                support: s as u16,
                neg: neg as u16,
            });
        }
        return;
    }
    gen(i + 1, x, s, neg, base, bins);
    for j in 0..9 {
        x[j] += base[i][j];
    }
    gen(i + 1, x, s | (1 << i), neg, base, bins);
    for j in 0..9 {
        x[j] -= 2 * base[i][j];
    }
    gen(i + 1, x, s | (1 << i), neg | (1 << i), base, bins);
    for j in 0..9 {
        x[j] += base[i][j];
    }
}
fn main() {
    let mut inp = String::new();
    io::stdin().read_to_string(&mut inp).unwrap();
    let rows: Vec<_> = inp.lines().collect();
    if rows.len() != 9
        || rows
            .iter()
            .any(|r| r.len() != 15 || !r.bytes().all(|c| c == b'+' || c == b'-'))
    {
        std::process::exit(2);
    }
    let cs: Vec<_> = rows.join("").chars().collect();
    let mut base = [[0i32; 9]; 15];
    for i in 0..9 {
        for j in 0..15 {
            base[j][i] = if cs[i * 15 + j] == '+' { 1 } else { -1 };
        }
    }
    let mut offset = 0i32;
    let mut sums = [0i32; 512];
    for i in 0..9 {
        offset = 4 * offset + 1;
        for x in 0..512 {
            sums[x] = 4 * sums[x] + ((x >> i) & 1) as i32;
        }
    }
    let mut bins = vec![Vec::<Term>::new(); 2 * 262144];
    let mut x = [0; 9];
    gen(0, &mut x, 0, 0, &base, &mut bins);
    let mut singles = 0u64;
    let mut pairs = 0u64;
    let mut triples = 0u64;
    let mut detectors = 0u64;
    let mut nonempty = 0u64;
    for row in 0..16384usize {
        let mut a = Vec::new();
        for i in 0..512 {
            if safe(sums[i], 1, offset, row, &bins) {
                a.push(i);
            }
        }
        if !a.is_empty() {
            nonempty += 1;
        }
        singles += a.len() as u64;
        let mut adj = vec![[false; 512]; 512];
        for &i in &a {
            for &j in &a {
                if j >= i {
                    break;
                }
                if safe(sums[i] - sums[j], 0, offset, row, &bins)
                    && safe(sums[i] + sums[j], 2, offset, row, &bins)
                {
                    adj[i][j] = true;
                    pairs += 1;
                    for &h in &a {
                        if h >= j {
                            break;
                        }
                        if !adj[i][h] || !adj[j][h] {
                            continue;
                        }
                        triples += 1;
                        let ok = safe(sums[i] + sums[j] + sums[h], 3, offset, row, &bins)
                            && safe(sums[i] + sums[j] - sums[h], 1, offset, row, &bins)
                            && safe(sums[i] - sums[j] + sums[h], 1, offset, row, &bins)
                            && safe(-sums[i] + sums[j] + sums[h], 1, offset, row, &bins);
                        if ok {
                            println!("FOUND {} {} {} {}", row, i, j, h);
                            detectors += 1;
                        }
                    }
                }
            }
        }
    }
    println!(
        "rows=16384 nonempty={} singles={} pairs={} triangles={} detectors={}",
        nonempty, singles, pairs, triples, detectors
    );
    if detectors > 0 {
        std::process::exit(1)
    }
}
fn safe(x: i32, k: i32, offset: i32, row: usize, bins: &[Vec<Term>]) -> bool {
    let target = x + ((3 - k) / 2) * offset;
    assert!((0..262144).contains(&target));
    for t in &bins[(k & 1) as usize * 262144 + target as usize] {
        if 2 * ((t.support & ((row as u16) ^ t.neg)).count_ones() as i32) + k
            == t.support.count_ones() as i32
        {
            return false;
        }
    }
    true
}
