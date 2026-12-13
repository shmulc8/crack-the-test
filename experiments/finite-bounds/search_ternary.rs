//! Replay the two successful annealing runs. This is a search heuristic.
//! Additive fingerprints can overcount relations. lift.py verifies outputs
//! independently using exact subset sums.
const HALF_SIZE: usize = 2187;
const BUCKETS: usize = 8192;

struct Search {
    q: usize,
    n: usize,
    mask: usize,
    power: [usize; 8],
    support: [i32; HALF_SIZE],
    signs: [[i32; 14]; 6],
    head: [i32; BUCKETS],
    epoch: [u64; BUCKETS],
    next: [i32; HALF_SIZE],
    step: u64,
    state: u64,
    row_hash: [u64; 6],
    column: [u64; 14],
    left: [u64; HALF_SIZE],
    right: [u64; HALF_SIZE],
}

impl Search {
    fn new(q: usize) -> Self {
        let n = if q == 5 { 11 } else { 14 };
        let mut search = Self {
            q,
            n,
            mask: 0,
            power: [1; 8],
            support: [0; HALF_SIZE],
            signs: [[0; 14]; 6],
            head: [0; BUCKETS],
            epoch: [0; BUCKETS],
            next: [0; HALF_SIZE],
            step: 0,
            state: if q == 5 { 11 } else { 131 },
            row_hash: [0; 6],
            column: [0; 14],
            left: [0; HALF_SIZE],
            right: [0; HALF_SIZE],
        };
        for i in 1..8 {
            search.power[i] = 3 * search.power[i - 1];
        }
        search.mask = (search.power[n / 2] * 3).next_power_of_two() - 1;
        for i in 0..q {
            search.row_hash[i] = search.random_word();
        }
        for i in 1..HALF_SIZE {
            search.support[i] = search.support[i / 3] + i32::from(i % 3 != 0);
        }
        search
    }

    fn random_word(&mut self) -> u64 {
        self.state ^= self.state << 13;
        self.state ^= self.state >> 7;
        self.state ^= self.state << 17;
        self.state
    }

    fn generate(sums: &mut [u64], columns: &[u64], powers: &[usize]) {
        sums[0] = 0;
        for (j, &column) in columns.iter().enumerate() {
            let size = powers[j];
            for i in 0..size {
                sums[size + i] = sums[i].wrapping_add(column);
                sums[2 * size + i] = sums[i].wrapping_sub(column);
            }
        }
    }

    fn cost(&mut self, limit: i32) -> i32 {
        for j in 0..self.n {
            if self.column[j] == 0 {
                return limit + 1;
            }
            for i in 0..j {
                if self.column[i] == self.column[j]
                    || self.column[i].wrapping_add(self.column[j]) == 0
                {
                    return limit + 1;
                }
            }
        }
        let b = self.n / 2;
        Self::generate(&mut self.left, &self.column[..b], &self.power);
        Self::generate(&mut self.right, &self.column[b..self.n], &self.power);
        self.step += 1;
        for i in 0..self.power[b] {
            let key = self.left[i] as usize & self.mask;
            self.next[i] = if self.epoch[key] == self.step {
                self.head[key]
            } else {
                -1
            };
            self.head[key] = i as i32;
            self.epoch[key] = self.step;
        }
        let mut score = 0;
        for i in 0..self.power[self.n - b] {
            let key = self.right[i] as usize & self.mask;
            if self.epoch[key] != self.step {
                continue;
            }
            let mut j = self.head[key];
            while j >= 0 {
                let index = j as usize;
                if self.left[index] == self.right[i] {
                    let size = self.support[index] + self.support[i];
                    if size != 0 {
                        score += if size < 5 {
                            11
                        } else if size == 5 {
                            4
                        } else {
                            1
                        };
                        if score > 2 * limit {
                            return limit + 1;
                        }
                    }
                }
                j = self.next[index];
            }
        }
        score / 2
    }

    fn run(&mut self) -> bool {
        for _ in 0..5000 {
            for j in 0..self.n {
                self.column[j] = 0;
                for i in 0..self.q {
                    self.signs[i][j] = (self.random_word() % 3) as i32 - 1;
                    let contribution = (self.signs[i][j] as u64).wrapping_mul(self.row_hash[i]);
                    self.column[j] = self.column[j].wrapping_add(contribution);
                }
            }
            let mut current = self.cost(100000);
            if current > 100000 {
                continue;
            }
            let length = 3000 + self.random_word() % 8000;
            for it in 0..length {
                if current == 0 {
                    break;
                }
                let t = 0.022f64.powf(it as f64 / length as f64) * (0.32 + current as f64 * 0.18);
                let i = (self.random_word() % self.q as u64) as usize;
                let j = (self.random_word() % self.n as u64) as usize;
                let x = self.signs[i][j];
                let y = (x + 2 + (self.random_word() % 2) as i32) % 3 - 1;
                let change = ((y - x) as u64).wrapping_mul(self.row_hash[i]);
                self.column[j] = self.column[j].wrapping_add(change);
                let u = (self.random_word() >> 11) as f64 * (1.0 / 9007199254740992.0);
                let limit = current - (t * (u + 1e-20).ln()) as i32;
                let candidate = self.cost(limit);
                if candidate <= limit {
                    self.signs[i][j] = y;
                    current = candidate;
                } else {
                    self.column[j] = self.column[j].wrapping_sub(change);
                }
            }
            if current == 0 {
                for row in &self.signs[..self.q] {
                    let line: String = row[..self.n]
                        .iter()
                        .map(|&x| b"-0+"[(x + 1) as usize] as char)
                        .collect();
                    println!("{line}");
                }
                return true;
            }
        }
        false
    }
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let q = match args.get(1).map(String::as_str) {
        Some("5") if args.len() == 2 => 5,
        Some("6") if args.len() == 2 => 6,
        _ => {
            eprintln!("usage: {} 5|6", args[0]);
            std::process::exit(2);
        }
    };
    if !Search::new(q).run() {
        eprintln!("search budget exhausted");
        std::process::exit(1);
    }
}
