//! Exact sign-matrix search using parity elimination.
//! Counts are nonzero ternary kernel vectors, including both orientations.
#![forbid(unsafe_code)]
#[path = "../verification/parity.rs"]
mod parity;
use std::{
    env, fs,
    time::{Duration, Instant},
};

type Result<T> = std::result::Result<T, String>;
#[derive(Clone)]
struct Matrix {
    rows: Vec<u64>,
    n: usize,
}
impl Matrix {
    fn read(path: &str, n: usize, q: Option<usize>) -> Result<Self> {
        let text = fs::read_to_string(path).map_err(|e| e.to_string())?;
        let lines: Vec<_> = text
            .lines()
            .map(str::trim)
            .filter(|s| !s.is_empty() && !s.starts_with('#'))
            .collect();
        if lines.is_empty()
            || lines.len() > 30
            || q.is_some_and(|q| q != lines.len())
            || lines
                .iter()
                .any(|s| s.len() != n || s.bytes().any(|b| b != b'+' && b != b'-'))
        {
            return Err(
                "expected a rectangular sign matrix with 1..30 rows and the requested width".into(),
            );
        }
        Ok(Self {
            n,
            rows: lines
                .iter()
                .map(|s| {
                    s.bytes()
                        .enumerate()
                        .fold(0, |v, (j, b)| v | ((b == b'+') as u64) << j)
                })
                .collect(),
        })
    }
    fn normalized(&self) -> Vec<u64> {
        let mut rows: Vec<_> = self.rows.iter().map(|r| r ^ self.rows[0]).collect();
        rows[0] = (1u64 << self.n) - 1;
        rows
    }
    fn append(&self, c: u64) -> Self {
        Self {
            n: self.n + 1,
            rows: self
                .rows
                .iter()
                .enumerate()
                .map(|(i, r)| r | ((c >> i) & 1) << self.n)
                .collect(),
        }
    }
    fn count(&self, limit: u64) -> u64 {
        let mut count = 0;
        parity::visit(&self.normalized(), self.n, |_, _| {
            count += 2;
            count <= limit
        });
        count
    }
    fn detects(&self) -> bool {
        parity::collision(&self.normalized(), self.n).is_none()
    }
    fn support(&self) -> u64 {
        let mut support = 0;
        let mut count = 0;
        parity::visit(&self.normalized(), self.n, |a, b| {
            support |= a | b;
            count += 1;
            count < 4096
        });
        support
    }
    fn save(&self, path: &str, nulls: u64, evals: u64) -> Result<()> {
        let mut s = format!("# n={} nulls={} evals={}\n", self.n, nulls, evals);
        for r in &self.rows {
            for j in 0..self.n {
                s.push(if r >> j & 1 != 0 { '+' } else { '-' });
            }
            s.push('\n');
        }
        fs::write(path, s).map_err(|e| e.to_string())
    }
}
fn number(s: &str, name: &str, min: u64, max: u64) -> Result<u64> {
    let v = s.parse::<u64>().map_err(|_| format!("invalid {name}"))?;
    if v < min || v > max {
        Err(format!("invalid {name}"))
    } else {
        Ok(v)
    }
}
struct Random(u64);
impl Random {
    fn new(seed: u64) -> Self {
        let state = seed.wrapping_mul(2654435761).wrapping_add(1);
        Self(if state == 0 { 1 } else { state })
    }
    fn next(&mut self) -> u64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        self.0
    }
    fn index(&mut self, n: usize) -> usize {
        (self.next() % n as u64) as usize
    }
}
fn col(c: u64, q: usize) -> String {
    (0..q)
        .map(|i| if c >> i & 1 != 0 { '+' } else { '-' })
        .collect()
}
// A relation involving the new coordinate has exactly one orientation with
// its coefficient +1. Therefore the number of unoriented such relations
// equals the number of ternary preimages of the appended column.
fn preimages(w: &Matrix, c: u64, limit: u64) -> u64 {
    let x = w.append(c);
    let mut count = 0;
    let bit = 1u64 << w.n;
    parity::visit(&x.normalized(), x.n, |a, b| {
        if (a | b) & bit != 0 {
            count += 1;
        }
        count <= limit
    });
    count
}
fn circulate(g1: u64, g2: u64) -> Matrix {
    let rows = (0..15)
        .map(|i| {
            let mut r = 0;
            for j in 0..15 {
                r |= ((g1 >> ((i + j) % 15)) & 1) << j;
                r |= ((g2 >> ((i + j) % 15)) & 1) << (15 + j);
            }
            r
        })
        .collect();
    Matrix { rows, n: 30 }
}
fn canonical_rotation(g: u64) -> bool {
    (0..15).all(|k| {
        let r = ((g >> k) | (g << (15 - k))) & 32767;
        r >= g && (r ^ 32767) >= g
    })
}
fn circ(a: &[String], g2range: Option<(u64, u64)>) -> Result<i32> {
    if a.len() != 4 && a.len() != 5 {
        return Err("usage: sa circ 30 START END [STRIDE] [--g2-start START --g2-end END]".into());
    }
    if a[1] != "30" {
        return Err("circ needs n == 30".into());
    }
    let lo = number(&a[2], "g1 start", 0, 32768)?;
    let hi = number(&a[3], "g1 end", lo, 32768)?;
    let stride = if a.len() == 5 {
        number(&a[4], "stride", 1, 32768)?
    } else {
        1
    };
    let (start, end) = g2range.unwrap_or((0, 32768));
    let (mut tried, mut found) = (0, 0);
    for g1 in (lo..hi).step_by(stride as usize) {
        if !canonical_rotation(g1) {
            continue;
        }
        for g2 in start..end {
            if (g2 ^ 32767) < g2 {
                continue;
            }
            tried += 1;
            let w = circulate(g1, g2);
            if w.detects() {
                found += 1;
                println!("CIRC FOUND g1={g1} g2={g2}");
                w.save(&format!("circ_{g1}_{g2}.txt"), 0, tried)?;
            }
        }
        println!("g1={g1} done tried={tried} found={found}");
    }
    println!("CIRC DONE range {lo}..{hi} g2={start}..{end} tried={tried} found={found}");
    Ok(if found > 0 { 0 } else { 2 })
}
fn optimize(a: &[String], height: Option<usize>) -> Result<i32> {
    if a.len() != 6 {
        return Err("usage: sa anneal|polish N SECONDS MATRIX|RAND RNGSEED OUT [--rows Q]".into());
    }
    let mode = &a[0];
    let n = number(&a[1], "n", 1, 30)? as usize;
    let seconds = number(&a[2], "seconds", 1, u32::MAX as u64)?;
    let mut rng = Random::new(number(&a[4], "rngseed", 0, u64::MAX)?);
    let mut w = if a[3] == "RAND" {
        if mode != "anneal" {
            return Err("polish requires a matrix file".into());
        }
        Matrix {
            n,
            rows: (0..height.unwrap_or(15))
                .map(|_| rng.next() & ((1 << n) - 1))
                .collect(),
        }
    } else {
        Matrix::read(&a[3], n, height)?
    };
    let start = Instant::now();
    let deadline = Duration::from_secs(seconds);
    let mut current = w.count(u64::MAX);
    let mut best = current;
    let mut saved = w.clone();
    let mut evals = 1;
    println!("{mode} start nulls={current}");
    saved.save(&a[5], best, evals)?;
    while start.elapsed() < deadline && best > 0 {
        if mode == "polish" {
            let support = w.support();
            let mut next = None;
            let mut candidate_best = current;
            'moves: for j in 0..n {
                if support >> j & 1 == 0 {
                    continue;
                }
                for i in 0..w.rows.len() {
                    if start.elapsed() >= deadline {
                        break 'moves;
                    }
                    w.rows[i] ^= 1 << j;
                    let value = w.count(candidate_best.saturating_sub(1));
                    evals += 1;
                    w.rows[i] ^= 1 << j;
                    if value < candidate_best {
                        candidate_best = value;
                        next = Some((i, j));
                        if value == 0 {
                            break 'moves;
                        }
                    }
                }
            }
            if let Some((i, j)) = next {
                w.rows[i] ^= 1 << j;
                current = candidate_best;
            } else {
                w = saved.clone();
                let support = w.support();
                let positions: Vec<_> = (0..n).filter(|j| support >> j & 1 != 0).collect();
                for _ in 0..(2 + rng.index(4)) {
                    let i = rng.index(w.rows.len());
                    let j = if positions.is_empty() {
                        rng.index(n)
                    } else {
                        positions[rng.index(positions.len())]
                    };
                    w.rows[i] ^= 1 << j;
                }
                current = w.count(u64::MAX);
                evals += 1;
            }
        } else {
            let i = rng.index(w.rows.len());
            let j = rng.index(n);
            let fraction = (start.elapsed().as_secs_f64() / seconds as f64).min(1.0);
            let temp = (0.32 + 0.18 * current as f64) * 0.022f64.powf(fraction);
            let u = ((rng.next() >> 11) as f64 + 0.5) / 9007199254740992.0;
            let limit = current.saturating_add((-temp * u.ln()) as u64);
            w.rows[i] ^= 1 << j;
            let value = w.count(limit);
            evals += 1;
            if value <= limit {
                current = value;
            } else {
                w.rows[i] ^= 1 << j;
            }
        }
        if current < best {
            best = current;
            saved = w.clone();
            saved.save(&a[5], best, evals)?;
            println!("NEW BEST {best} evals={evals}");
        }
    }
    saved.save(&a[5], best, evals)?;
    println!("FINAL {mode} n={n} best={best} evals={evals}");
    Ok(if best == 0 { 0 } else { 2 })
}
fn run() -> Result<i32> {
    let raw: Vec<String> = env::args().skip(1).collect();
    let mut a = vec![];
    let mut height = None;
    let (mut g2start, mut g2end) = (None, None);
    let mut i = 0;
    while i < raw.len() {
        match raw[i].as_str() {
            "--rows" | "--g2-start" | "--g2-end" => {
                let value = raw.get(i + 1).ok_or("missing option value")?;
                match raw[i].as_str() {
                    "--rows" => {
                        if height.is_some() {
                            return Err("duplicate --rows".into());
                        }
                        height = Some(number(value, "rows", 1, 30)? as usize);
                    }
                    "--g2-start" => {
                        if g2start.is_some() {
                            return Err("duplicate --g2-start".into());
                        }
                        g2start = Some(number(value, "g2 start", 0, 32768)?);
                    }
                    _ => {
                        if g2end.is_some() {
                            return Err("duplicate --g2-end".into());
                        }
                        g2end = Some(number(value, "g2 end", 0, 32768)?);
                    }
                }
                i += 2;
            }
            x if x.starts_with("--") => return Err(format!("unsupported option {x}")),
            _ => {
                a.push(raw[i].clone());
                i += 1;
            }
        }
    }
    let mode = a
        .first()
        .ok_or("usage: sa count|extend|pair|circ|anneal|polish ...")?
        .as_str();
    if mode == "circ" {
        if height.is_some() {
            return Err("circ uses exactly 15 rows".into());
        }
        let range = if g2start.is_some() || g2end.is_some() {
            let (lo, hi) = (g2start.unwrap_or(0), g2end.unwrap_or(32768));
            if lo > hi {
                return Err("invalid g2 range".into());
            }
            Some((lo, hi))
        } else {
            None
        };
        return circ(&a, range);
    }
    if g2start.is_some() || g2end.is_some() {
        return Err("g2 options are only supported by circ".into());
    }
    if mode == "anneal" || mode == "polish" {
        return optimize(&a, height);
    }
    match mode {
        "count" => {
            if a.len() != 3 {
                return Err("usage: sa count FILE N [--rows Q]".into());
            }
            let n = number(&a[2], "n", 1, 30)? as usize;
            let w = Matrix::read(&a[1], n, height)?;
            println!("nulls={}", w.count(u64::MAX));
            Ok(0)
        }
        "extend" | "pair" => {
            if (mode == "extend" && a.len() != 5 && a.len() != 6)
                || (mode == "pair" && a.len() != 3)
            {
                return Err(
                    "usage: sa extend N FILE START END [THRESHOLD] | sa pair N FILE".into(),
                );
            }
            let n = number(&a[1], "n", 1, if mode == "pair" { 28 } else { 29 })? as usize;
            let w = Matrix::read(&a[2], n, height)?;
            let q = w.rows.len();
            let max = 1u64 << q;
            if mode == "extend" {
                let lo = number(&a[3], "candidate start", 0, max)?;
                let hi = number(&a[4], "candidate end", lo, max)?;
                let threshold = if a.len() == 6 {
                    number(&a[5], "threshold", 0, u64::MAX)?
                } else {
                    4
                };
                for c in lo..hi {
                    let count = preimages(&w, c, threshold);
                    if count <= threshold {
                        println!(
                            "{} cand={c} count={count} col={}",
                            if count == 0 { "ZERO" } else { "LOW" },
                            col(c, q)
                        );
                    }
                }
                println!("range {lo}..{hi} done");
                Ok(0)
            } else {
                if !w.detects() {
                    return Err("pair requires a detecting base matrix".into());
                }
                let columns: Vec<_> = (0..max).filter(|&c| w.append(c).detects()).collect();
                println!("zero-preimage columns: {}", columns.len());
                let mut pairs = 0;
                for (i, &c) in columns.iter().enumerate() {
                    let x = w.append(c);
                    for (j, &b) in columns.iter().enumerate().skip(i + 1) {
                        if x.append(b).detects() {
                            pairs += 1;
                            println!("PAIR i={i} j={j} c1={} c2={}", col(c, q), col(b, q));
                        }
                    }
                }
                println!(
                    "pair scan done: {} zero-cols, {pairs} valid pairs",
                    columns.len()
                );
                Ok(if pairs > 0 { 0 } else { 2 })
            }
        }
        _ => Err("unknown mode".into()),
    }
}
fn main() {
    std::process::exit(match run() {
        Ok(code) => code,
        Err(e) => {
            eprintln!("{e}");
            1
        }
    });
}
#[cfg(test)]
#[path = "sa_tests.rs"]
mod tests;
