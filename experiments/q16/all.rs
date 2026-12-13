//! Canonical enumeration of detecting 7-cube bases and balanced extensions.
//! All arithmetic that intentionally models unsigned machine words wraps explicitly.
#![forbid(unsafe_code)]
mod split;
use split::{Config, Scan, Stats};
use std::fs::File;
use std::io::{self, BufReader, Read, Write};
use std::sync::atomic::{AtomicUsize, Ordering};
use std::thread;
use std::time::Instant;

#[derive(Clone, Copy)]
struct Image {
    p: usize,
    shift: u8,
}
type Task = [usize; 7];
#[inline]
fn index(a: usize, b: usize, c: usize) -> usize {
    (a * 128 + b) * 128 + c
}
fn next_permutation<T: Ord>(a: &mut [T]) -> bool {
    let Some(i) = (0..a.len().saturating_sub(1))
        .rev()
        .find(|&i| a[i] < a[i + 1])
    else {
        return false;
    };
    let j = (i + 1..a.len()).rev().find(|&j| a[j] > a[i]).unwrap();
    a.swap(i, j);
    a[i + 1..].reverse();
    true
}
struct Context {
    perm: Vec<[u8; 128]>,
    enc: [u32; 128],
    types: Vec<u8>,
    moves: Vec<Vec<Image>>,
    representatives: Vec<[usize; 4]>,
    plan: Vec<Config>,
    last: usize,
}
impl Context {
    fn setup(last: usize) -> Self {
        let mut perm = Vec::with_capacity(5040);
        let mut inv = Vec::with_capacity(5040);
        let mut order = [0usize, 1, 2, 3, 4, 5, 6];
        loop {
            let mut p = [0u8; 128];
            let mut inverse = [0u8; 128];
            for i in 0..128 {
                let mut v = 0;
                for k in 0..7 {
                    v |= ((i >> k) & 1) << order[k];
                }
                p[i] = v as u8;
                inverse[v] = i as u8;
            }
            perm.push(p);
            inv.push(inverse);
            if !next_permutation(&mut order) {
                break;
            }
        }
        assert_eq!(perm.len(), 5040);
        let mut enc = [0u32; 128];
        for x in 0..128 {
            enc[x] = 1;
            for i in 0..7 {
                enc[x] = 16 * enc[x] + ((x >> i) & 1) as u32;
            }
        }
        let mut types = vec![0u8; 128 * 128 * 128];
        let mut moves = vec![Vec::new(); 128 * 128 * 128];
        let mut representatives = vec![[0; 4]];
        for i in 1..128 {
            for j in i + 1..128 {
                for k in j + 1..128 {
                    if types[index(i, j, k)] != 0 {
                        continue;
                    }
                    let id = representatives.len();
                    assert!(id < 256);
                    let f = [0, i, j, k];
                    representatives.push(f);
                    for p in 0..5040 {
                        for y in f {
                            let mut t = [0usize; 3];
                            let mut n = 0;
                            for r in f {
                                if r != y {
                                    t[n] = inv[p][r ^ y] as usize;
                                    n += 1;
                                }
                            }
                            t.sort_unstable();
                            moves[index(t[0], t[1], t[2])].push(Image { p, shift: y as u8 });
                            loop {
                                types[index(t[0], t[1], t[2])] = id as u8;
                                if !next_permutation(&mut t) {
                                    break;
                                }
                            }
                        }
                    }
                }
            }
        }
        assert_eq!(representatives.len() - 1, 203);
        eprintln!("four-set orbits: {}", representatives.len() - 1);
        Self {
            perm,
            enc,
            types,
            moves,
            representatives,
            plan: (10..=13).map(|m| Config::new(m, 16 - m, 12)).collect(),
            last,
        }
    }
}
#[derive(Clone, Copy, Default)]
struct Digest {
    count: u64,
    xorhash: u64,
    sumhash: u64,
}
impl Digest {
    fn insert(&mut self, a: &[usize]) {
        let mut z = 0u64;
        for &x in a {
            z = z.wrapping_mul(257).wrapping_add(x as u64 + 1);
        }
        z = (z ^ (z >> 30)).wrapping_mul(0xbf58476d1ce4e5b9);
        z = (z ^ (z >> 27)).wrapping_mul(0x94d049bb133111eb);
        z ^= z >> 31;
        self.count += 1;
        self.xorhash ^= z;
        self.sumhash = self.sumhash.wrapping_add(z);
    }
    fn add(&mut self, b: &Self) {
        self.count += b.count;
        self.xorhash ^= b.xorhash;
        self.sumhash = self.sumhash.wrapping_add(b.sumhash);
    }
    fn show(&self, k: usize) {
        println!(
            "m={} count={} xor={:016x} sum={:016x}",
            k, self.count, self.xorhash, self.sumhash
        );
    }
}
struct Search<'a> {
    ctx: &'a Context,
    proof: Vec<Scan<'a>>,
    hist: [Digest; 15],
    a: [usize; 15],
    id: usize,
    set: [u128; 15],
    maps: Vec<Image>,
    tab: Vec<u32>,
    data: Vec<u32>,
    creating: bool,
    tasks: Vec<Task>,
}
impl<'a> Search<'a> {
    fn new(ctx: &'a Context) -> Self {
        Self {
            ctx,
            proof: ctx.plan.iter().map(Scan::new).collect(),
            hist: [Digest::default(); 15],
            a: [0; 15],
            id: 0,
            set: [0; 15],
            maps: Vec::new(),
            tab: vec![0; 32768],
            data: vec![0; 6561],
            creating: false,
            tasks: Vec::new(),
        }
    }
    // A lexicographic improvement must lower the four-point orbit
    // or tie it. Each new tying quadruple contains the last point.
    // Retain every tying map, including those inherited from the parent.
    fn canonical(&mut self, k: usize) -> bool {
        let x = self.a[k - 1];
        let s = self.set[k - 1] | (1u128 << x);
        self.set[k] = s;
        for i in 0..k - 3 {
            for j in i + 1..k - 2 {
                for l in j + 1..k - 1 {
                    let h =
                        self.ctx.types[index(x ^ self.a[i], x ^ self.a[j], x ^ self.a[l])] as usize;
                    if h < self.id {
                        return false;
                    }
                    if h != self.id {
                        continue;
                    }
                    let mut r = [x ^ self.a[i], x ^ self.a[j], x ^ self.a[l]];
                    r.sort_unstable();
                    for m in &self.ctx.moves[index(r[0], r[1], r[2])] {
                        self.maps.push(Image {
                            p: m.p,
                            shift: m.shift ^ self.ctx.perm[m.p][x],
                        });
                    }
                }
            }
        }
        for m in &self.maps {
            let mut b = 0u128;
            let p = &self.ctx.perm[m.p];
            for i in 0..k {
                b |= 1u128 << (p[self.a[i]] ^ m.shift);
            }
            let diff = b ^ s;
            if b & (diff & diff.wrapping_neg()) != 0 {
                return false;
            }
        }
        true
    }
    #[inline]
    fn slot(x: u32) -> usize {
        (x.wrapping_mul(2654435761) >> 17) as usize
    }
    #[inline]
    fn contains(&self, x: u32) -> bool {
        if x == 0 {
            return true;
        }
        let mut t = Self::slot(x);
        while self.tab[t] != 0 {
            if self.tab[t] == x {
                return true;
            }
            t = (t + 1) & 32767;
        }
        false
    }
    fn build(&mut self) {
        self.tab.fill(0);
        self.data[0] = 0;
        let mut n = 1;
        for i in 0..8 {
            let c = self.ctx.enc[self.a[i]];
            for j in 0..n {
                self.data[j + n] = self.data[j].wrapping_add(c);
                self.data[j + 2 * n] = self.data[j].wrapping_sub(c);
            }
            n *= 3;
        }
        for i in 1..n {
            let x = self.data[i];
            let mut t = Self::slot(x);
            while self.tab[t] != 0 && self.tab[t] != x {
                t = (t + 1) & 32767;
            }
            self.tab[t] = x;
        }
    }
    // The first eight columns use a table of all 3^8 signed sums.
    // Filter new columns by recursing only on the suffix. Modulo 2^32
    // is exact for zero tests because every signed digit has size <16.
    fn forbidden(&self, k: usize, x: u32) -> bool {
        if k == 8 {
            return self.contains(x);
        }
        if k == 0 {
            return x == 0;
        }
        let c = self.ctx.enc[self.a[k - 1]];
        self.forbidden(k - 1, x)
            || self.forbidden(k - 1, x.wrapping_add(c))
            || self.forbidden(k - 1, x.wrapping_sub(c))
    }
    fn dfs(&mut self, k: usize, candidates: &[usize]) {
        self.hist[k].insert(&self.a[..k]);
        if (10..=13).contains(&k) {
            let mut base = [0u8; 13];
            for i in 0..k {
                base[i] = self.a[i] as u8;
            }
            self.proof[k - 10].run(&base[..k]);
        }
        if k == 6 && self.ctx.last > 6 && self.creating {
            self.tasks.push([
                self.id, self.a[0], self.a[1], self.a[2], self.a[3], self.a[4], self.a[5],
            ]);
            return;
        }
        if k == self.ctx.last || candidates.is_empty() {
            return;
        }
        if k == 8 {
            self.build();
        }
        let mut live = [0usize; 128];
        let mut n = 0;
        for &x in candidates {
            if !self.forbidden(k, self.ctx.enc[x]) {
                live[n] = x;
                n += 1;
            }
        }
        for i in 0..n {
            self.a[k] = live[i];
            let old = self.maps.len();
            if self.canonical(k + 1) {
                self.dfs(k + 1, &live[i + 1..n]);
            }
            self.maps.truncate(old);
        }
    }
    // Restore the stabilizer tests for a specific six-column prefix.
    // Starting with every larger candidate is safe because dfs checks
    // membership against the complete prefix before extending.
    fn follow(&mut self, t: &Task) {
        self.id = t[0];
        self.a[..6].copy_from_slice(&t[1..7]);
        self.set[4] = 0;
        for i in 0..4 {
            self.set[4] |= 1u128 << self.a[i];
        }
        self.maps
            .clone_from(&self.ctx.moves[index(self.a[1], self.a[2], self.a[3])]);
        assert!(self.canonical(5) && self.canonical(6));
        let mut cand = [0usize; 128];
        let mut n = 0;
        for x in self.a[5] + 1..128 {
            cand[n] = x;
            n += 1;
        }
        self.dfs(6, &cand[..n]);
    }
    fn root(&mut self, r: usize) {
        self.id = r;
        self.a[..4].copy_from_slice(&self.ctx.representatives[r]);
        self.set[4] = 0;
        for i in 0..4 {
            self.set[4] |= 1u128 << self.a[i];
        }
        if self.forbidden(3, self.ctx.enc[self.a[3]]) {
            return;
        }
        self.maps
            .clone_from(&self.ctx.moves[index(self.a[1], self.a[2], self.a[3])]);
        let mut cand = [0usize; 128];
        let mut n = 0;
        for x in self.a[3] + 1..128 {
            cand[n] = x;
            n += 1;
        }
        self.dfs(4, &cand[..n]);
    }
}
fn run() -> Result<i32, String> {
    let args: Vec<String> = std::env::args().collect();
    if !(3..=5).contains(&args.len()) {
        return Err("usage: all MAX_COLUMNS THREADS [FILE | PARTS PART]".into());
    }
    let number = |i: usize| {
        args[i]
            .parse::<usize>()
            .map_err(|_| format!("invalid integer: {}", args[i]))
    };
    if args.len() == 4 && args[1] == "--control15" {
        let data = std::fs::read(&args[3]).map_err(|e| e.to_string())?;
        return Ok(split::control(number(2)?, &data));
    }
    let last = number(1)?;
    let workers = number(2)?;
    if !(4..=14).contains(&last) || !(1..=64).contains(&workers) {
        return Err("invalid size or worker count".into());
    }
    if args.len() == 4 {
        let file = File::open(&args[3]).map_err(|e| e.to_string())?;
        let mut file = BufReader::new(file);
        let mut bytes = vec![0u8; last];
        let mut a = [0usize; 14];
        let mut digest = Digest::default();
        loop {
            let n = file.read(&mut bytes[..1]).map_err(|e| e.to_string())?;
            if n == 0 {
                break;
            }
            file.read_exact(&mut bytes[1..])
                .map_err(|e| e.to_string())?;
            for i in 0..last {
                a[i] = bytes[i] as usize;
            }
            digest.insert(&a[..last]);
        }
        digest.show(last);
        return Ok(0);
    }
    let (parts, part) = if args.len() == 5 {
        (number(3)?, number(4)?)
    } else {
        (1, 0)
    };
    if parts == 0 || part >= parts || (parts > 1 && last <= 6) {
        return Err("invalid partition".into());
    }
    let ctx = Context::setup(last);
    let mut seed = Search::new(&ctx);
    seed.creating = true;
    for i in 1..ctx.representatives.len() {
        seed.root(i);
    }
    let mut grand = [Digest::default(); 15];
    for k in 4..=if last > 6 { 5 } else { last } {
        grand[k] = seed.hist[k];
    }
    let tasks = std::mem::take(&mut seed.tasks);
    let count = tasks.len();
    if last > 6 {
        assert_eq!(count, 16557);
    }
    drop(seed);
    eprintln!("frontier={} part={}/{}", count, part, parts);
    let next = AtomicUsize::new(0);
    let done = AtomicUsize::new(0);
    let start = Instant::now();
    let mut reducer: [Stats; 4] = Default::default();
    thread::scope(|scope| {
        let mut handles = Vec::new();
        for _ in 0..workers {
            let ctx = &ctx;
            let tasks = &tasks;
            let next = &next;
            let done = &done;
            handles.push(scope.spawn(move || {
                let mut search = Search::new(ctx);
                loop {
                    let t = next.fetch_add(1, Ordering::Relaxed);
                    let Some(index) = t.checked_mul(parts).and_then(|x| part.checked_add(x)) else {
                        break;
                    };
                    if index >= count {
                        break;
                    }
                    search.follow(&tasks[index]);
                    done.fetch_add(1, Ordering::Relaxed);
                }
                (
                    search.hist,
                    search
                        .proof
                        .into_iter()
                        .map(|s| s.stats)
                        .collect::<Vec<_>>(),
                )
            }));
        }
        for handle in handles {
            let (hist, stats) = handle.join().expect("search worker failed");
            for k in 4..=last {
                grand[k].add(&hist[k]);
            }
            for (a, b) in reducer.iter_mut().zip(stats) {
                a.add(b);
            }
        }
    });
    let expected = if part >= count {
        0
    } else {
        1 + (count - 1 - part) / parts
    };
    assert_eq!(done.load(Ordering::Relaxed), expected);
    for k in if parts == 1 { 4 } else { 6 }..=last {
        grand[k].show(k);
    }
    for (i, r) in reducer.iter().enumerate() {
        assert_eq!(r.bases, grand[10 + i].count);
        if i == 3 {
            assert_eq!(r.extra, 128 * r.bases);
        }
        r.report(i + 10);
    }
    io::stdout().flush().map_err(|e| e.to_string())?;
    if reducer.iter().any(|r| r.found != 0) || grand[14].count != 0 {
        return Ok(1);
    }
    eprintln!("seconds={:.3}", start.elapsed().as_secs_f64());
    Ok(0)
}
fn main() {
    match run() {
        Ok(code) => std::process::exit(code),
        Err(error) => {
            eprintln!("{}", error);
            std::process::exit(2);
        }
    }
}
