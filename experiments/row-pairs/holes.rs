//! Rust port of holes.cpp.  It uses the same packed-byte arithmetic and
//! output protocol, with std threads and no external crates.
use std::io::{self, Read};
use std::sync::Arc;
use std::thread;

type U = u64;
type Bits = u128;
const UNIT: U = 0x0101_0101_0101_01;

#[derive(Clone, Copy)]
struct Masks {
    a: u16,
    b: u16,
}
#[derive(Clone, Copy, Default)]
struct Stats {
    bases: u64,
    edges: u64,
    triangles: u64,
    fours: u64,
    residual: u64,
    max_edges: u64,
}
fn first(x: Bits) -> usize {
    x.trailing_zeros() as usize
}
fn index7(mut x: U) -> usize {
    let mut s = 0usize;
    for _ in 0..7 {
        s = 3 * s + (x & 255) as usize;
        x >>= 8;
    }
    s
}

fn parse_bases(text: &str, m: usize) -> Result<Vec<[u8; 13]>, String> {
    let mut out = Vec::new();
    for line in text.lines() {
        if !line.starts_with("SOLUTION") {
            continue;
        }
        let p = line.find(": types ").ok_or("malformed solution")?;
        let mut rest = &line[p + 8..];
        let mut c = [0u8; 13];
        for j in 0..m {
            let e = rest.find(char::is_whitespace).unwrap_or(rest.len());
            if e == 0 {
                return Err("missing column".into());
            }
            let v: u16 = rest[..e].parse().map_err(|_| "bad column")?;
            if v >= 128 || (j == 0 && v != 0) || (j > 0 && v <= c[j - 1] as u16) {
                return Err("invalid column".into());
            }
            c[j] = v as u8;
            rest = rest[e..].trim_start();
        }
        if !rest.is_empty() {
            return Err("extra column".into());
        }
        out.push(c);
    }
    if out.is_empty() {
        return Err("no bases supplied".into());
    }
    Ok(out)
}

fn scan(
    cols: &[u8; 13],
    m: usize,
    code: &[U; 128],
    delta: &[[usize; 128]; 128],
    plan: &[Masks],
) -> Stats {
    let mut out = Stats::default();
    out.bases = 1;
    let mut sums = [0u64; 8192];
    for i in 0..m {
        let c = code[cols[i] as usize];
        for j in 0..(1usize << i) {
            sums[(1 << i) + j] = sums[j] + c;
        }
    }
    let mut hit = [false; 2187];
    for q in plan {
        let v = 64 * UNIT + sums[q.a as usize] - sums[q.b as usize];
        if ((v + 62 * UNIT) | (v - 63 * UNIT)) & (128 * UNIT) != 0 {
            continue;
        }
        let k = index7(v - 63 * UNIT);
        hit[k] = true;
        hit[2186 - k] = true;
    }
    if hit[1093] {
        return out;
    }
    let mut adj = [0u128; 128];
    for i in 0..128 {
        for j in 0..i {
            if !hit[delta[i][j]] {
                out.edges += 1;
                let common = adj[i] & adj[j];
                let mut t = common;
                while t != 0 {
                    let k = first(t);
                    t &= t - 1;
                    out.triangles += 1;
                    let mut s = common & adj[k];
                    while s != 0 {
                        let l = first(s);
                        s &= s - 1;
                        out.fours += 1;
                        let vv = [
                            64 * UNIT + code[i] + code[j] - code[k] - code[l],
                            64 * UNIT + code[i] + code[k] - code[j] - code[l],
                            64 * UNIT + code[i] + code[l] - code[j] - code[k],
                        ];
                        let mut bad = vv.iter().any(|&x| x == 64 * UNIT);
                        if !bad {
                            'p: for q in plan {
                                let x = 64 * UNIT + sums[q.a as usize] - sums[q.b as usize];
                                let y = 128 * UNIT - x;
                                if vv.iter().any(|&v| v == x || v == y) {
                                    bad = true;
                                    break 'p;
                                }
                            }
                        }
                        if !bad {
                            out.residual += 1;
                        }
                    }
                }
                adj[i] |= 1u128 << j;
            }
        }
    }
    out.max_edges = out.edges;
    out
}

fn main() -> Result<(), i32> {
    let a: Vec<String> = std::env::args().collect();
    if a.len() != 3 {
        eprintln!("usage: holes 12|13 THREADS < enumeration.log");
        return Err(2);
    }
    let m: usize = a[1].parse().map_err(|_| 2i32)?;
    let workers: usize = a[2].parse().map_err(|_| 2i32)?;
    if (m != 12 && m != 13) || workers == 0 || workers > 128 {
        return Err(2);
    }
    let mut text = String::new();
    io::stdin().read_to_string(&mut text).map_err(|_| 2i32)?;
    let bases = parse_bases(&text, m).map_err(|e| {
        eprintln!("{}", e);
        2i32
    })?;
    let mut code = [0u64; 128];
    for x in 0..128 {
        for j in 0..7 {
            code[x] |= (((x >> j) & 1) as u64) << (8 * j);
        }
    }
    let mut delta = [[0usize; 128]; 128];
    for x in 0..128 {
        for y in 0..128 {
            let mut v = 0u64;
            for j in 0..7 {
                let d = ((x >> j) & 1) as i32 - ((y >> j) & 1) as i32;
                v |= ((d + 1) as u64) << (8 * j);
            }
            delta[x][y] = index7(v);
        }
    }
    let mut plan = Vec::new();
    for a0 in 1u16..(1u16 << m) {
        let rest = ((1u16 << m) - 1) ^ a0;
        let mut b = rest;
        loop {
            if a0.count_ones() == b.count_ones() && b > a0 {
                plan.push(Masks { a: a0, b });
            }
            if b == 0 {
                break;
            }
            b = (b - 1) & rest;
        }
    }
    let bases = Arc::new(bases);
    let code = Arc::new(code);
    let delta = Arc::new(delta);
    let plan = Arc::new(plan);
    let mut hs = Vec::new();
    for w in 0..workers {
        let bs = Arc::clone(&bases);
        let co = Arc::clone(&code);
        let de = Arc::clone(&delta);
        let pl = Arc::clone(&plan);
        hs.push(thread::spawn(move || {
            let mut s = Stats::default();
            for i in (w..bs.len()).step_by(workers) {
                let x = scan(&bs[i], m, &co, &de, &pl);
                s.bases += x.bases;
                s.edges += x.edges;
                s.triangles += x.triangles;
                s.fours += x.fours;
                s.residual += x.residual;
                s.max_edges = s.max_edges.max(x.max_edges);
            }
            s
        }));
    }
    let mut all = Stats::default();
    for h in hs {
        let s = h.join().map_err(|_| 2i32)?;
        all.bases += s.bases;
        all.edges += s.edges;
        all.triangles += s.triangles;
        all.fours += s.fours;
        all.residual += s.residual;
        all.max_edges = all.max_edges.max(s.max_edges);
    }
    println!(
        "m={} masks={} bases={} edges={} max_edges={} triangles={} K4={} surviving_K4={}",
        m,
        plan.len(),
        all.bases,
        all.edges,
        all.max_edges,
        all.triangles,
        all.fours,
        all.residual
    );
    if (m == 13 && all.triangles > 0) || (m == 12 && all.residual > 0) {
        return Err(1);
    }
    Ok(())
}
