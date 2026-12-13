//! Exhaustive five-row ternary detector catalogue using exact integer tests.
//! Usage: catalogue 11|12 5|6 PARTS PART. Only the Rust standard library is used.
use std::fmt::Write as FmtWrite;
use std::io::{self, Write};

fn encode(a: [i32; 5]) -> i32 {
    a.into_iter().fold(0, |x, y| 13 * x + y).abs()
}
fn permutation_next(a: &mut [usize; 5]) -> bool {
    let Some(i) = (0..4).rev().find(|&i| a[i] < a[i + 1]) else {
        return false;
    };
    let j = (i + 1..5).rev().find(|&j| a[i] < a[j]).unwrap();
    a.swap(i, j);
    a[i + 1..].reverse();
    true
}
struct Search {
    last: usize,
    depth: usize,
    parts: u64,
    part: u64,
    group: Vec<[u8; 121]>,
    maps: Vec<Vec<usize>>,
    val: [i32; 121],
    weight: [i32; 121],
    vectors: [[i32; 5]; 121],
    a: [usize; 12],
    sums: Vec<i32>,
    lengths: [usize; 9],
    extra: [i32; 12],
    marks: Vec<u32>,
    stamp: u32,
    adj: [u128; 121],
    counts: [u64; 13],
    frontier: u64,
    solutions: u64,
    output: String,
}
impl Search {
    fn new(last: usize, depth: usize, parts: u64, part: u64) -> Self {
        let mut s = Self {
            last,
            depth,
            parts,
            part,
            group: Vec::new(),
            maps: vec![vec![]; 121],
            val: [0; 121],
            weight: [0; 121],
            vectors: [[0; 5]; 121],
            a: [0; 12],
            sums: vec![0; 6561],
            lengths: [1; 9],
            extra: [0; 12],
            marks: vec![0; 400000],
            stamp: 0,
            adj: [0; 121],
            counts: [0; 13],
            frontier: 0,
            solutions: 0,
            output: String::new(),
        };
        let mut priority = Vec::new();
        for i in 1..=121i32 {
            let mut r = i;
            let mut count = 0;
            for _ in 0..5 {
                let x = (r + 1) % 3 - 1;
                r = (r - x) / 3;
                count += x.abs();
            }
            priority.push((-count, i));
        }
        priority.sort_unstable();
        for (i, &(negative_weight, mut r)) in priority.iter().enumerate() {
            for x in &mut s.vectors[i] {
                *x = (r + 1) % 3 - 1;
                r = (r - *x) / 3;
            }
            s.val[i] = encode(s.vectors[i]);
            s.weight[i] = -negative_weight;
        }
        let mut order = [0, 1, 2, 3, 4];
        loop {
            for mask in 0..16 {
                let mut action = [0; 121];
                for (i, entry) in action.iter_mut().enumerate() {
                    let mut x = [0; 5];
                    for k in 0..5 {
                        x[k] = s.vectors[i][order[k]] * if mask >> k & 1 != 0 { -1 } else { 1 };
                    }
                    let u = s
                        .val
                        .iter()
                        .position(|&v| v == encode(x))
                        .expect("missing projective type");
                    *entry = u as u8;
                    if u == 0 || s.weight[u] != s.weight[u - 1] {
                        s.maps[i].push(s.group.len());
                    }
                }
                s.group.push(action);
            }
            if !permutation_next(&mut order) {
                break;
            }
        }
        assert_eq!(s.group.len(), 1920);
        for j in 0..8 {
            s.lengths[j + 1] = 3 * s.lengths[j];
        }
        s
    }
    fn canonical(&self, k: usize, original: u128) -> bool {
        for i in 0..k {
            if self.weight[self.a[i]] != self.weight[self.a[0]] {
                break;
            }
            for &id in &self.maps[self.a[i]] {
                let p = &self.group[id];
                let mut image = 0u128;
                for j in 0..k {
                    image |= 1u128 << p[self.a[j]];
                }
                let diff = image ^ original;
                if image & (diff & diff.wrapping_neg()) != 0 {
                    return false;
                }
            }
        }
        true
    }
    #[inline]
    fn present(&self, x: i32) -> bool {
        self.marks[x.unsigned_abs() as usize] == self.stamp
    }
    fn possible(&self, k: usize, x: i32) -> bool {
        if k == 0 {
            return !self.present(x);
        }
        let u = self.extra[k - 1];
        self.possible(k - 1, x) && self.possible(k - 1, x + u) && self.possible(k - 1, x - u)
    }
    fn extend(&mut self, k: usize, mut candidates: u128) {
        let need = self.last - self.depth - k;
        let mut size = candidates.count_ones() as usize;
        while size >= need {
            let x = candidates.trailing_zeros() as usize;
            candidates &= candidates - 1;
            size -= 1;
            let next = candidates & self.adj[x];
            if need > 1 && next == 0 {
                continue;
            }
            if k >= 2 && !self.possible(k, self.val[x]) {
                continue;
            }
            self.a[self.depth + k] = x;
            self.extra[k] = self.val[x];
            self.counts[self.depth + k + 1] += 1;
            if need == 1 {
                let mut original = 0;
                for j in 0..self.last {
                    original |= 1u128 << self.a[j];
                }
                if !self.canonical(self.last, original) {
                    continue;
                }
                self.solutions += 1;
                self.output.push_str("matrix");
                for j in 0..self.last {
                    write!(self.output, " {}", self.a[j]).unwrap();
                }
                self.output.push('\n');
                for i in 0..5 {
                    for j in 0..self.last {
                        self.output
                            .push(b"-0+"[(1 + self.vectors[self.a[j]][i]) as usize] as char);
                    }
                    self.output.push('\n');
                }
            } else {
                self.extend(k + 1, next);
            }
        }
    }
    fn finish(&mut self, k: usize) {
        self.stamp = self.stamp.checked_add(1).expect("stamp overflow");
        for i in 0..self.lengths[k] {
            self.marks[self.sums[i].unsigned_abs() as usize] = self.stamp;
        }
        let mut choices = 0u128;
        for i in (self.a[k - 1] + 1..121).rev() {
            if self.present(self.val[i]) {
                continue;
            }
            let mut mask = 0;
            let mut y = choices;
            while y != 0 {
                let j = y.trailing_zeros() as usize;
                y &= y - 1;
                if !self.present(self.val[i] + self.val[j])
                    && !self.present(self.val[i] - self.val[j])
                {
                    mask |= 1u128 << j;
                }
            }
            self.adj[i] = mask;
            choices |= 1u128 << i;
        }
        self.extend(0, choices);
    }
    fn generate(&mut self, k: usize, original: u128) {
        if k == 4 {
            let index = self.frontier;
            self.frontier += 1;
            if index % self.parts != self.part {
                return;
            }
        }
        self.counts[k] += 1;
        if k == self.depth {
            self.finish(k);
            return;
        }
        let start = if k == 0 { 0 } else { self.a[k - 1] + 1 };
        for i in start..=121 - (self.last - k) {
            if k == 0 && i > 0 && self.weight[i] == self.weight[i - 1] {
                continue;
            }
            self.a[k] = i;
            let next = original | (1u128 << i);
            if self.sums[..self.lengths[k]].contains(&self.val[i]) || !self.canonical(k + 1, next) {
                continue;
            }
            let len = self.lengths[k];
            for j in 0..len {
                self.sums[j + len] = self.sums[j] + self.val[i];
                self.sums[j + 2 * len] = self.sums[j] - self.val[i];
            }
            self.generate(k + 1, next);
        }
    }
    fn run(&mut self) -> io::Result<i32> {
        self.generate(0, 0);
        self.output.push_str("counts");
        for j in 0..=self.last {
            write!(self.output, " {}", self.counts[j]).unwrap();
        }
        write!(
            self.output,
            "\nfrontier={}\nclasses={}\n",
            self.frontier, self.solutions
        )
        .unwrap();
        let stdout = io::stdout();
        let mut out = stdout.lock();
        out.write_all(self.output.as_bytes())?;
        out.flush()?;
        Ok(if self.last == 12 && self.solutions != 0 {
            1
        } else {
            0
        })
    }
}
fn main() {
    let args: Vec<_> = std::env::args().skip(1).collect();
    if args.len() != 4 {
        std::process::exit(2);
    }
    let parsed: Option<Vec<usize>> = args.iter().map(|s| s.parse().ok()).collect();
    let Some(p) = parsed else {
        std::process::exit(2)
    };
    let (last, depth, parts, part) = (p[0], p[1], p[2], p[3]);
    if ![11, 12].contains(&last) || ![5, 6].contains(&depth) || parts == 0 || part >= parts {
        std::process::exit(2);
    }
    let result = Search::new(last, depth, parts as u64, part as u64).run();
    std::process::exit(result.unwrap_or(2));
}
