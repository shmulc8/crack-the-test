//! Test all paired constructions with binary inputs. Option --witnesses
//! emits a minimum-support preimage of each of the 243 ternary targets.
use std::io::{self, Read};
const COUNT: usize = 1936;
const L: usize = 31;
fn main() {
    let args: Vec<_> = std::env::args().skip(1).collect();
    let witnesses = args == ["--witnesses"];
    assert!(args.is_empty() || witnesses, "usage: pair18 [--witnesses]");
    let mut s = String::new();
    io::stdin().read_to_string(&mut s).unwrap();
    let mut it = s.split_whitespace();
    let mut avoid = vec![[0u64; L]; 59049];
    let mut opts = Vec::new();
    for m in 0..65536usize {
        if m.count_ones() != 6 {
            continue;
        }
        let mut sums = vec![[0i32; 5]; 729];
        let mut n = 1;
        for j in 0..16 {
            if m >> j & 1 == 0 {
                continue;
            }
            for i in 0..n {
                sums[i + n] = sums[i];
                sums[i + 2 * n] = sums[i];
                for z in 0..5 {
                    let q = if j >> z & 1 == 1 { 1 } else { -1 };
                    sums[i + n][z] += q;
                    sums[i + 2 * n][z] -= q;
                }
            }
            n *= 3;
        }
        if sums[1..n].iter().any(|x| x.iter().all(|&v| v == 0)) {
            continue;
        }
        let id = opts.len();
        if id >= COUNT {
            std::process::exit(2)
        };
        opts.push(m);
        for x in &mut avoid {
            x[id / 64] |= 1u64 << (id % 64);
        }
        for t in &sums {
            let mut q = 0;
            let mut ok = true;
            for &v in t {
                if v.abs() > 4 {
                    ok = false;
                    break;
                }
                q = q * 9 + (v + 4) as usize;
            }
            if ok {
                avoid[q][id / 64] &= !(1u64 << (id % 64));
            }
        }
    }
    if opts.len() != COUNT {
        std::process::exit(2)
    };
    let mut seeds = 0u64;
    let mut attempts = 0u64;
    let mut checks = 0u64;
    let mut lifts = 0u64;
    let mut survive = 0u64;
    loop {
        match it.next() {
            None => break,
            Some(x) if x == "matrix" => {}
            Some(_) => std::process::exit(2),
        }
        seeds += 1;
        for _ in 0..11 {
            if it.next().is_none() {
                std::process::exit(2);
            }
        }
        let mut d = [[0i32; 5]; 11];
        let mut blanks = Vec::new();
        for i in 0..5 {
            let row = it.next().unwrap();
            if row.len() != 11 {
                std::process::exit(2)
            };
            for (j, c) in row.chars().enumerate() {
                if c != '0' && c != '+' && c != '-' {
                    std::process::exit(2)
                };
                d[j][i] = if c == '+' {
                    1
                } else if c == '-' {
                    -1
                } else {
                    blanks.push((j, i));
                    0
                };
            }
        }
        let mut repr = vec![Vec::<[i8; 11]>::new(); 243];
        fn fill(
            j: usize,
            x: [i32; 5],
            z: [i8; 11],
            d: &[[i32; 5]; 11],
            repr: &mut [Vec<[i8; 11]>],
        ) {
            if j == 11 {
                if x.iter().all(|v| v.abs() <= 1) {
                    let k = (x.iter().fold(0i32, |a, &v| a * 3 + v) + 121) as usize;
                    repr[k].push(z);
                }
                return;
            }
            for u in -1..=1i8 {
                let mut xx = x;
                for i in 0..5 {
                    xx[i] += u as i32 * d[j][i];
                }
                let mut zz = z;
                zz[j] = u;
                fill(j + 1, xx, zz, d, repr);
            }
        }
        fill(0, [0; 5], [0; 11], &d, &mut repr);
        if repr[121].len() != 1 || repr.iter().any(|v| v.is_empty()) {
            std::process::exit(2)
        };
        if witnesses {
            // lexicographic order on {-1,0,1}^5, last coordinate fastest
            for choices in &repr {
                let z = choices
                    .iter()
                    .min_by_key(|z| z.iter().filter(|&&x| x != 0).count())
                    .unwrap();
                let text: String = z
                    .iter()
                    .map(|&v| b"-0+"[(v + 1) as usize] as char)
                    .collect();
                println!("{text}");
            }
            continue;
        }
        assert!((0..5).all(|i| blanks.iter().filter(|&&(_, r)| r == i).count() <= 3));
        for mask in 0..(1usize << blanks.len()) {
            lifts += 1;
            for a in 0..16 {
                for b in 0..32 {
                    attempts += 1;
                    let mut cand = [u64::MAX; L];
                    cand[L - 1] = (1u64 << (COUNT % 64)) - 1;
                    let mut dd = [0i32; 5];
                    let mut uu = [0i32; 5];
                    for i in 0..5 {
                        dd[i] = ((a >> i) & 1) as i32 - ((b >> i) & 1) as i32;
                        uu[i] = ((a >> i) & 1) as i32 + ((b >> i) & 1) as i32 - 1;
                    }
                    let di = (dd.iter().fold(0i32, |q, &v| q * 3 + v) + 121) as usize;
                    for y in &repr[di] {
                        let mut r = uu;
                        for (t, &(j, i)) in blanks.iter().enumerate() {
                            r[i] -= y[j] as i32 * if mask >> t & 1 == 1 { 1 } else { -1 };
                        }
                        let mut q = 0usize;
                        for &v in &r {
                            assert!(v.abs() <= 4);
                            q = q * 9 + (v + 4) as usize;
                        }

                        for l in 0..L {
                            cand[l] &= avoid[q][l];
                        }
                        checks += 1;
                        if cand.iter().all(|&v| v == 0) {
                            break;
                        }
                    }
                    for l in 0..L {
                        let mut v = cand[l];
                        while v != 0 {
                            let i = l * 64 + v.trailing_zeros() as usize;
                            println!(
                                "WITNESS seed={} fill={} a={} b={} signmask={}",
                                seeds, mask, a, b, opts[i]
                            );
                            survive += 1;
                            if survive >= 10 {
                                std::process::exit(1)
                            };
                            v &= v - 1;
                        }
                    }
                }
            }
        }
    }
    assert_eq!(seeds, 30, "expected complete catalogue");
    if witnesses {
        return;
    }
    println!(
        "seeds={} signsets={} fills={} trials={} checks={} matrices={} survivors={}",
        seeds,
        opts.len(),
        lifts,
        attempts,
        checks,
        attempts * COUNT as u64,
        survive
    );
    if survive > 0 {
        std::process::exit(1)
    }
}
