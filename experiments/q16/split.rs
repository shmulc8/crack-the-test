//! Balanced differences, pivot symmetry and short collisions.
//! All support bounds count occupied positions on both sides together.
const UNIT: u64 = 0x01010101010101;
const HIGH: u64 = 128 * UNIT;
const N: usize = 32768;
fn fail(s: &str) -> ! {
    eprintln!("{s}");
    std::process::exit(2)
}
pub struct Config {
    extra: Vec<(usize, usize)>,
    m: usize,
    d: usize,
    plan: Vec<(usize, usize)>,
    twos: Vec<(usize, usize)>,
    threes: Vec<(usize, usize)>,
    tern: [i32; 128],
    exact: [i32; 128],
    pos: [usize; 1094],
    neg: [usize; 1094],
    free: [usize; 1094],
    col: [u64; 128],
    apart: [[u64; 3]; 128],
}
impl Config {
    pub fn new(m: usize, d: usize, budget: usize) -> Self {
        let mut c = Self {
            m,
            d,
            extra: vec![],
            plan: vec![],
            twos: vec![],
            threes: vec![],
            tern: [0; 128],
            exact: [0; 128],
            pos: [0; 1094],
            neg: [0; 1094],
            free: [0; 1094],
            col: [0; 128],
            apart: [[0; 3]; 128],
        };
        for i in 0..128 {
            for j in (0..7).rev() {
                let z = ((i >> j) & 1) as i32;
                c.tern[i] = 3 * c.tern[i] + z;
                c.exact[i] = 11 * c.exact[i] + z;
                c.col[i] |= (z as u64) << (8 * j);
            }
            let mut k = 0;
            for r in 1..7 {
                for s in 0..r {
                    c.apart[i][k / 7] |= ((((i >> r) ^ (i >> s)) & 1) as u64) << (8 * (k % 7));
                    k += 1;
                }
            }
        }
        for i in 0..128 {
            for j in 0..i {
                let t = (c.tern[i] - c.tern[j]) as usize;
                c.pos[t] = i & !j;
                c.neg[t] = j & !i;
                c.free[t] = 127 ^ (i ^ j);
            }
        }
        // For d <= 2, block A contains fourteen columns. Finish the
        // first thirteen by checking all 128 possible extra columns.
        if m == 13 {
            for a in 1usize..(1 << 13) {
                if a.count_ones() > 6 {
                    continue;
                }
                let rest = 8191 ^ a;
                let mut b = rest;
                loop {
                    if a.count_ones() == b.count_ones() + 1 {
                        c.extra.push((a, b));
                    }
                    if b == 0 {
                        break;
                    }
                    b = (b - 1) & rest;
                }
            }
            assert_eq!(c.extra.len(), 199927);
        }
        for a in 1usize..(1 << m) {
            let r = ((1 << m) - 1) ^ a;
            let mut b = r;
            while b > a {
                if a.count_ones() == b.count_ones() {
                    let cost = 2 * a.count_ones() as usize;
                    if cost + 2 <= budget {
                        c.plan.push((a, b));
                    }
                    if cost + 4 <= budget {
                        c.twos.push((a, b));
                    }
                    if cost + 6 <= budget {
                        c.threes.push((a, b));
                    }
                }
                b = (b - 1) & r;
            }
        }
        c
    }
}
#[derive(Default)]
pub struct Stats {
    pub extra: u64,
    pub bases: u64,
    skip: u64,
    cliques: u64,
    rows: u64,
    tables: u64,
    passes4: u64,
    pub found: u64,
}
impl Stats {
    pub fn report(&self, m: usize) {
        println!(
            "m={} checked={} cliques={} rows={} tables={} passes={} found={} extensions={}",
            m,
            self.bases - self.skip,
            self.cliques,
            self.rows,
            self.tables,
            self.passes4,
            self.found,
            self.extra
        );
    }
    pub fn add(&mut self, a: Self) {
        self.extra += a.extra;
        self.bases += a.bases;
        self.skip += a.skip;
        self.cliques += a.cliques;
        self.rows += a.rows;
        self.tables += a.tables;
        self.passes4 += a.passes4;
        self.found += a.found;
    }
}
pub struct Scan<'a> {
    c: &'a Config,
    pub stats: Stats,
    chosen: [usize; 6],
    sum: Vec<i32>,
    sp: Vec<u64>,
    st: Vec<i32>,
    table: Vec<i32>,
    pivot: u64,
    dist: [u64; 3],
    base: [u8; 13],
    ready: bool,
}
impl<'a> Scan<'a> {
    pub fn new(c: &'a Config) -> Self {
        Self {
            c,
            stats: Stats::default(),
            chosen: [0; 6],
            sum: vec![0; 1 << c.m],
            sp: vec![0; 1 << c.m],
            st: vec![0; 1 << c.m],
            table: vec![0; N],
            pivot: 0,
            dist: [0; 3],
            base: [0; 13],
            ready: false,
        }
    }
    #[inline]
    fn slot(v: i32) -> usize {
        ((v as u32).wrapping_mul(2654435761) >> 17) as usize
    }
    fn prepare(&mut self) {
        self.ready = true;
        self.stats.tables += 1;
        self.sum[0] = 0;
        for j in 0..self.c.m {
            let c = self.c.exact[self.base[j] as usize];
            for i in 0..(1 << j) {
                self.sum[i + (1 << j)] = self.sum[i] + c;
            }
        }
        // Only built for m <= 12. At most 28,116 insertions.
        assert!(self.c.twos.len() < N);
        self.table.fill(0);
        for &(a, b) in &self.c.twos {
            let v = (self.sum[a] - self.sum[b]).abs();
            let mut p = Self::slot(v);
            while self.table[p] != 0 && self.table[p] != v {
                p = (p + 1) & (N - 1);
            }
            self.table[p] = v;
        }
    }
    #[inline]
    fn hit(&self, a: i32) -> bool {
        if a == 0 {
            return true;
        }
        let v = a.abs();
        let mut p = Self::slot(v);
        while self.table[p] != 0 {
            if self.table[p] == v {
                return true;
            }
            p = (p + 1) & (N - 1);
        }
        false
    }
    fn test(&mut self, counts: u64) {
        let c = self.c;
        let d = c.d;
        self.stats.cliques += 1;
        // Reject a byte outside [d-s,s] before checking all 21 distances.
        if ((self.pivot + counts).wrapping_sub((64 + d as u64) * UNIT)
            | self.pivot.wrapping_sub(counts).wrapping_sub(64 * UNIT))
            & HIGH
            != 0
        {
            return;
        }
        for k in 0..3 {
            let mut q = self.dist[k];
            for i in 0..d {
                q += c.apart[self.chosen[i]][k];
            }
            if (q.wrapping_sub(d as u64 * UNIT) | (c.m as u64 * UNIT).wrapping_sub(q)) & HIGH != 0 {
                return;
            }
        }
        self.stats.rows += 1;
        if d >= 4 && !self.ready {
            self.prepare();
        }
        let mut b = [0; 6];
        let mut total = 0;
        for i in 0..d {
            b[i] = c.exact[self.chosen[i]];
            total += b[i];
        }
        for l in 3..d {
            for k in 2..l {
                for j in 1..k {
                    for i in 0..j {
                        let (x, y, z, w) = (b[i], b[j], b[k], b[l]);
                        if self.hit(x + y - z - w)
                            || self.hit(x + z - y - w)
                            || self.hit(x + w - y - z)
                        {
                            return;
                        }
                    }
                }
            }
        }
        self.stats.passes4 += 1;
        if d == 6 {
            for j in 1..5 {
                for k in j + 1..6 {
                    let v = (2 * (b[0] + b[j] + b[k]) - total).abs();
                    if v == 0 {
                        return;
                    }
                    if self.hit(v) {
                        for &(p, r) in &c.threes {
                            if (self.sum[p] - self.sum[r]).abs() == v {
                                return;
                            }
                        }
                    }
                }
            }
        }
        self.stats.found += 1;
        let a = self.base[..c.m]
            .iter()
            .map(|x| x.to_string())
            .collect::<Vec<_>>()
            .join(" ");
        let b = self.chosen[..d]
            .iter()
            .map(|x| x.to_string())
            .collect::<Vec<_>>()
            .join(" ");
        println!("WITNESS A {a} B {b}");
    }
    fn sums(&mut self, x: &[u8]) {
        let c = self.c;
        self.sp[0] = 0;
        self.st[0] = 0;
        for j in 0..c.m {
            let v = c.col[x[j] as usize];
            let t = c.tern[x[j] as usize];
            for i in 0..(1 << j) {
                self.sp[i + (1 << j)] = self.sp[i] + v;
                self.st[i + (1 << j)] = self.st[i] + t;
            }
        }
    }
    fn check_extra(&mut self) {
        // A signed sum of these columns equals a bit vector iff every
        // biased byte lies in [64,65]. A borrow is caught at its first byte.
        let mut seen = 0u128;
        for &(a, b) in &self.c.extra {
            let v = 64 * UNIT + self.sp[a] - self.sp[b];
            if ((v + 62 * UNIT) | v.wrapping_sub(64 * UNIT)) & HIGH != 0 {
                continue;
            }
            let mut y = 0;
            for j in 0..7 {
                y |= ((v >> (8 * j)) & 1) << j;
            }
            seen |= 1u128 << y;
            if seen == u128::MAX {
                break;
            }
        }
        assert_eq!(seen, u128::MAX, "unblocked fourteenth column");
        self.stats.extra += 128;
    }
    pub fn run(&mut self, x: &[u8]) {
        let c = self.c;
        self.stats.bases += 1;
        assert_eq!(x.len(), c.m);
        let mut cnt = [0; 7];
        for j in 0..c.m {
            if x[j] >= 128 || (if j == 0 { x[j] != 0 } else { x[j] <= x[j - 1] }) {
                fail("bad base");
            }
            for i in 0..7 {
                cnt[i] += ((x[j] >> i) & 1) as usize;
            }
        }
        if c.m == 13 {
            self.sums(x);
            self.check_extra();
        }
        self.pivot = 64 * UNIT;
        for i in 0..7 {
            let t = cnt[i].min(c.m - cnt[i]);
            if 2 * t < c.d {
                self.stats.skip += 1;
                return;
            }
            self.pivot += (t as u64) << (8 * i);
        }
        self.base[..c.m].copy_from_slice(x);
        self.ready = false;
        for k in 0..3 {
            self.dist[k] = 0;
            for j in 0..c.m {
                self.dist[k] += c.apart[x[j] as usize][k];
            }
        }
        if c.m != 13 {
            self.sums(x);
        }
        // Pair differences lie in {-1,0,1}^7. Base three gives a
        // unique key, and free bits recover all pairs with that key.
        let mut seen = [false; 1094];
        for &(a, b) in &c.plan {
            let v = 64 * UNIT + self.sp[a] - self.sp[b];
            if (v + 62 * UNIT | v.wrapping_sub(63 * UNIT)) & HIGH != 0 {
                continue;
            }
            seen[(self.st[a] - self.st[b]).unsigned_abs() as usize] = true;
        }
        if seen[0] {
            fail("base collision");
        }
        let mut adj = [0u128; 128];
        for t in 1..=1093 {
            if !seen[t] {
                let z = c.free[t];
                let mut u = z;
                loop {
                    adj[c.pos[t] | u] |= 1u128 << (c.neg[t] | u);
                    if u == 0 {
                        break;
                    }
                    u = (u - 1) & z;
                }
            }
        }
        // Interchanging pivots complements B. Keep max(B)+min(B)>=127.
        for i in 64..128 {
            self.chosen[0] = i;
            let a = adj[i] & (!0u128 << (127 - i));
            let mut p = a;
            while p != 0 {
                let j = p.trailing_zeros() as usize;
                p &= p - 1;
                self.chosen[1] = j;
                let b = a & adj[j];
                let mut q = b;
                while q != 0 {
                    let k = q.trailing_zeros() as usize;
                    q &= q - 1;
                    self.chosen[2] = k;
                    let cc = b & adj[k];
                    if c.d == 3 {
                        self.test(c.col[i] + c.col[j] + c.col[k]);
                        continue;
                    }
                    let mut r = cc;
                    while r != 0 {
                        let l = r.trailing_zeros() as usize;
                        r &= r - 1;
                        self.chosen[3] = l;
                        let e = cc & adj[l];
                        if c.d == 4 {
                            self.test(c.col[i] + c.col[j] + c.col[k] + c.col[l]);
                            continue;
                        }
                        let mut s = e;
                        while s != 0 {
                            let h = s.trailing_zeros() as usize;
                            s &= s - 1;
                            self.chosen[4] = h;
                            let w = c.col[i] + c.col[j] + c.col[k] + c.col[l] + c.col[h];
                            if c.d == 5 {
                                self.test(w);
                            } else {
                                let mut t = e & adj[h];
                                while t != 0 {
                                    let g = t.trailing_zeros() as usize;
                                    t &= t - 1;
                                    self.chosen[5] = g;
                                    self.test(w + c.col[g]);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

pub fn control(m: usize, data: &[u8]) -> i32 {
    assert!(m == 9 || m == 10);
    let c = Config::new(m, 15 - m, 16);
    let mut scan = Scan::new(&c);
    assert!(!data.is_empty() && data.len() % m == 0);
    for x in data.chunks_exact(m) {
        scan.run(x);
    }
    scan.stats.report(m);
    i32::from(scan.stats.found != 0)
}
