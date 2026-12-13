//! Independent five-column catalogue checker, ported from alternate.cpp.
use std::io::{self, Write};

type V = [i32; 5];
type Map = [usize; 121];

fn weight(a: &V) -> i32 {
    a.iter().map(|x| x.abs()).sum()
}
fn pack(a: &V) -> i32 {
    a.iter().fold(0, |s, &x| s * 16 + x)
}
fn orient(mut a: V) -> V {
    for &x in &a {
        if x != 0 {
            if x < 0 {
                for y in &mut a {
                    *y = -*y;
                }
            }
            return a;
        }
    }
    panic!("zero type")
}
fn next_perm(a: &mut [usize; 5]) -> bool {
    let Some(i) = (0..4).rev().find(|&i| a[i] < a[i + 1]) else {
        return false;
    };
    let j = (i + 1..5).rev().find(|&j| a[i] < a[j]).unwrap();
    a.swap(i, j);
    a[i + 1..].reverse();
    true
}

struct Search {
    types: Vec<V>,
    codes: [i32; 121],
    maps: Vec<Map>,
    columns: [usize; 11],
    generation: u32,
    lookup: Vec<u32>,
    full: u32,
    classes: u32,
    partial: Vec<Vec<i32>>,
}
impl Search {
    fn new() -> Self {
        let mut types = Vec::new();
        for n in 0..243 {
            let mut u = n;
            let mut x = [0; 5];
            for a in &mut x {
                *a = u % 3 - 1;
                u = (u - (*a + 1)) / 3;
            }
            if weight(&x) != 0 && orient(x) == x {
                types.push(x);
            }
        }
        types.sort_by(|a, b| weight(b).cmp(&weight(a)).then_with(|| a.cmp(b)));
        assert_eq!(types.len(), 121);
        let mut codes = [0; 121];
        for i in 0..121 {
            codes[i] = pack(&types[i]);
        }
        let mut maps = Vec::new();
        let mut p = [0, 1, 2, 3, 4];
        loop {
            for mask in (0..32).step_by(2) {
                let mut m = [0usize; 121];
                for i in 0..121 {
                    let mut y = [0; 5];
                    for j in 0..5 {
                        y[j] = types[i][p[j]] * if mask >> j & 1 != 0 { -1 } else { 1 };
                    }
                    let q = orient(y);
                    m[i] = types.iter().position(|z| *z == q).unwrap();
                }
                maps.push(m);
            }
            if !next_perm(&mut p) {
                break;
            }
        }
        assert_eq!(maps.len(), 1920);
        let mut partial = vec![Vec::new(); 7];
        partial[0] = vec![0];
        for k in 1..7 {
            partial[k] = vec![0; 3usize.pow(k as u32)];
        }
        Search {
            types,
            codes,
            maps,
            columns: [0; 11],
            generation: 0,
            lookup: vec![0; 1 << 20],
            full: 0,
            classes: 0,
            partial,
        }
    }
    fn least(&self, k: usize) -> bool {
        for m in &self.maps {
            let mut image = vec![0usize; k];
            let mut minimum = 121;
            for i in 0..k {
                image[i] = m[self.columns[i]];
                minimum = minimum.min(image[i]);
            }
            if minimum < self.columns[0] {
                return false;
            }
            if minimum == self.columns[0] {
                image.sort_unstable();
                if image[..k] < self.columns[..k] {
                    return false;
                }
            }
        }
        true
    }
    #[inline]
    fn present(&self, x: i32) -> bool {
        self.lookup[(x as u32 & ((1 << 20) - 1)) as usize] == self.generation
    }
    fn compatible(&self, x: i32, y: i32, level: usize, n: usize) -> bool {
        for i in 0..n {
            let z = x + self.partial[level][i];
            if self.present((z + y) & ((1 << 20) - 1)) || self.present((z - y) & ((1 << 20) - 1)) {
                return false;
            }
        }
        true
    }
    fn extend(&mut self, k: usize, options: &[usize]) {
        let need = 11 - k;
        if options.len() < need {
            return;
        }
        for i in 0..=options.len() - need {
            let a = options[i];
            self.columns[k] = a;
            if k == 10 {
                self.full += 1;
                if self.least(11) {
                    self.classes += 1;
                    self.emit();
                }
                continue;
            }
            let mut next = Vec::new();
            for (off, &b) in options[i + 1..].iter().enumerate() {
                if self.compatible(
                    self.codes[a],
                    self.codes[b],
                    k - 5,
                    self.partial[k - 5].len(),
                ) {
                    next.push(b);
                }
                let j = i + 1 + off;
                if next.len() + options.len() - j - 1 < 10 - k {
                    break;
                }
            }
            if next.len() < 10 - k {
                continue;
            }
            for j in 0..self.partial[k - 5].len() {
                let z = self.partial[k - 5][j];
                self.partial[k - 4][3 * j] = z;
                self.partial[k - 4][3 * j + 1] = z + self.codes[a];
                self.partial[k - 4][3 * j + 2] = z - self.codes[a];
            }
            self.extend(k + 1, &next);
        }
    }
    fn base(&mut self, k: usize, sums: &[i32]) {
        if k == 5 {
            self.generation += 1;
            assert_ne!(self.generation, 0);
            for &z in sums {
                self.lookup[(z as u32 & ((1 << 20) - 1)) as usize] = self.generation;
            }
            let mut options = Vec::new();
            for a in self.columns[4] + 1..121 {
                if !self.present(self.codes[a]) {
                    options.push(a);
                }
            }
            self.extend(5, &options);
            return;
        }
        let start = if k == 0 { 0 } else { self.columns[k - 1] + 1 };
        for a in start..=121 - (11 - k) {
            self.columns[k] = a;
            if !self.least(k + 1) || sums.iter().any(|&z| z == self.codes[a]) {
                continue;
            }
            let mut larger = sums.to_vec();
            for &v in sums {
                larger.push(v + self.codes[a]);
                larger.push(v - self.codes[a]);
            }
            self.base(k + 1, &larger);
        }
    }
    fn emit(&self) {
        let mut out = io::stdout().lock();
        write!(out, "matrix").unwrap();
        for j in 0..11 {
            write!(out, " {}", self.columns[j]).unwrap();
        }
        writeln!(out).unwrap();
        for r in 0..5 {
            for j in 0..11 {
                out.write_all(
                    &[b'-', b'0', b'+'][(1 + self.types[self.columns[j]][r]) as usize..][..1],
                )
                .unwrap();
            }
            writeln!(out).unwrap();
        }
    }
}
fn main() {
    let mut s = Search::new();
    s.base(0, &[0]);
    eprintln!(
        "prefixes={} lists={} classes={}",
        s.generation, s.full, s.classes
    );
    std::process::exit(if s.classes == 30 { 0 } else { 1 });
}
