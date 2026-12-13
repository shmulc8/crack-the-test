//! Minimize collisions after replacing any two sign rows of a given matrix.
//! Each fixed set of eight rows has a small ternary kernel, computed once.
//! The replacement row masks tell exactly which relations remain balanced.
#![forbid(unsafe_code)]
mod columns;
mod edits;
#[path = "../../verification/parity.rs"]
pub mod parity;
use std::io::{self, Read};

const WIDTH: usize = 18;
const TYPES: usize = 1 << (WIDTH - 1);
const FULL: u64 = (1 << WIDTH) - 1;
const LIMIT: u64 = 64;

fn pair(rows: &[u64], i: usize, j: usize) -> u64 {
    let fixed: Vec<_> = (0..10)
        .filter(|&k| k != i && k != j)
        .map(|k| rows[k])
        .collect();
    let pivot = fixed[0];
    let mut binary: Vec<_> = fixed.iter().map(|r| r ^ pivot).collect();
    binary[0] = FULL;
    let mut rel = Vec::new();
    parity::visit(&binary, WIDTH, |x, y| {
        assert_eq!(x.count_ones(), y.count_ones());
        rel.push(((x | y).count_ones(), x, y));
        true
    });
    rel.sort_unstable();
    assert!(!rel.is_empty());
    // A column represents all possible rows, up to an overall sign.
    // Store short (more costly) relations first for early termination.
    let blocks = rel.len().div_ceil(64);
    let mut ties = vec![0u64; TYPES * blocks];
    let mut costs = Vec::new();
    let mut incumbent = 0;
    for (k, &(weight, a, b)) in rel.iter().enumerate() {
        let cost = 1u64 << (WIDTH - weight as usize);
        costs.push(cost);
        let tied = |r: u64| (a & r).count_ones() == (b & r).count_ones();
        if tied(rows[i] ^ pivot) && tied(rows[j] ^ pivot) {
            incumbent += cost;
        }
        for r in 0..TYPES {
            if tied(r as u64) {
                ties[(k / 64) * TYPES + r] |= 1u64 << (k % 64);
            }
        }
    }
    assert_eq!(incumbent, LIMIT, "expected a 64-pair starting point");
    let heavy = costs.iter().take_while(|&&c| c >= LIMIT).count();
    let first = if heavy >= 64 {
        u64::MAX
    } else {
        (1u64 << heavy) - 1
    };
    let mut best = LIMIT;
    let mut winner = None;
    let mut reached = 0u64;
    for x in 0..TYPES {
        let a = ties[x] & first;
        // Include x=y, because the replacement rows need not be distinct.
        'candidate: for y in 0..=x {
            if a & ties[y] != 0 {
                continue;
            }
            reached += 1;
            let mut amount = 0u64;
            for z in 0..blocks {
                let mut common = ties[z * TYPES + x] & ties[z * TYPES + y];
                while common != 0 {
                    let k = 64 * z + common.trailing_zeros() as usize;
                    amount += costs[k];
                    if amount >= best {
                        continue 'candidate;
                    }
                    common &= common - 1;
                }
            }
            best = amount;
            winner = Some((x as u64 ^ pivot, y as u64 ^ pivot));
            if best == 0 {
                break;
            }
        }
        if best == 0 {
            break;
        }
    }
    println!(
        "drop={i},{j} relations={} heavy={heavy} reached={reached} min={best}",
        rel.len()
    );
    if let Some((x, y)) = winner {
        let mut repaired = rows.to_vec();
        repaired[i] = x;
        repaired[j] = y;
        for r in repaired {
            println!(
                "{}",
                (0..WIDTH)
                    .map(|k| if r & (1 << k) == 0 { '+' } else { '-' })
                    .collect::<String>()
            );
        }
    }
    best
}
fn main() {
    let mut s = String::new();
    io::stdin().read_to_string(&mut s).unwrap();
    let rows: Vec<_> = s
        .lines()
        .map(|line| {
            assert!(line.len() == WIDTH && line.bytes().all(|c| c == b'+' || c == b'-'));
            line.bytes()
                .enumerate()
                .fold(0u64, |r, (k, c)| r | (((c == b'-') as u64) << k))
        })
        .collect();
    assert_eq!(rows.len(), 10);
    if std::env::args().nth(1).as_deref() == Some("--edits") {
        assert_eq!(std::env::args().len(), 2);
        return edits::check(&rows);
    }
    if let Some(flag @ ("--columns" | "--extend" | "--keep14")) = std::env::args().nth(1).as_deref()
    {
        let keep14 = flag == "--keep14";
        let total = if keep14 { 3060 } else { 816 };
        let range: Vec<usize> = std::env::args()
            .skip(2)
            .map(|s| s.parse().unwrap())
            .collect();
        let (start, end) = match range.as_slice() {
            [] => (0, total),
            &[start, end] if start < end && end <= total => (start, end),
            _ => panic!("expected {flag} [start end] within 0..{total}"),
        };
        let goal = if flag == "--columns" { 3 } else { 4 };
        return columns::check(&rows, goal, start, end, keep14);
    }
    let args: Vec<_> = std::env::args()
        .skip(1)
        .map(|s| s.parse::<usize>().unwrap())
        .collect();
    assert!(args.is_empty() || args.len() == 2 && args[0] < args[1] && args[1] < 10);
    let mut best = LIMIT;
    for i in 0..10 {
        for j in i + 1..10 {
            if args.is_empty() || args == [i, j] {
                best = best.min(pair(&rows, i, j));
            }
        }
    }
    println!("minimum={best}");
}
