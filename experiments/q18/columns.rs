//! Keep 14 or 15 columns and test every completion by three or four new columns.
//! Only signed sums in [-4,4]^10 can block a completion.
use super::WIDTH;
// Ten six-bit lanes. Even after adding or subtracting 15 columns, each
// biased digit is in [17,47], so lane arithmetic has no carries or borrows.
const UNIT: u64 = ((1u64 << 60) - 1) / 63;
const ZERO: u64 = 32 * UNIT;
const RADIX: usize = 5usize.pow(10);
fn column(bits: usize) -> u64 {
    let mut value = 0;
    for j in 0..10 {
        value |= (((bits >> j) & 1) as u64) << (6 * j);
    }
    (2 * value).wrapping_sub(UNIT)
}
#[inline]
fn index(v: u64) -> usize {
    // All coordinates have the same parity. Separate the parities, then
    // map each digit in [-4,4] to floor((digit+4)/2) in base five.
    let a = (v - 28 * UNIT) >> 1;
    let mut code = 0;
    for j in 0..10 {
        code = 5 * code + ((a >> (6 * j)) & 7) as usize;
    }
    code + ((v & 1) as usize) * RADIX
}
#[inline]
fn record(v: u64, table: &mut [bool]) {
    if (v + 4 * UNIT) & ZERO == ZERO && (v - 5 * UNIT) & ZERO == 0 {
        table[index(v)] = true;
        table[index(2 * ZERO - v)] = true;
    }
}
fn sums(rest: &[u64], v: u64, table: &mut [bool]) {
    for (i, &c) in rest.iter().enumerate() {
        for w in [v.wrapping_add(c), v.wrapping_sub(c)] {
            record(w, table);
            sums(&rest[i + 1..], w, table);
        }
    }
}
fn core(fixed: &[u64], table: &mut [bool]) -> bool {
    table.fill(false);
    // Fix first nonzero coefficient positive and store both orientations.
    for (i, &c) in fixed.iter().enumerate() {
        let w = ZERO.wrapping_add(c);
        record(w, table);
        sums(&fixed[i + 1..], w, table);
    }
    if table[index(ZERO)] {
        return false;
    }
    table[index(ZERO)] = true; // the empty sum can block a new relation
    true
}

fn extend(
    table: &[bool],
    picked: &mut Vec<u64>,
    choices: &[u64],
    goal: usize,
    counts: &mut [u64; 5],
    stop_at_goal: bool,
) -> bool {
    counts[picked.len()] += 1;
    if picked.len() == goal {
        return stop_at_goal;
    }
    // Test relations by the last new column used. Its coefficient
    // can be fixed to +1. Each earlier one can be zero or either sign.
    let mut shifts = [ZERO; 27];
    let mut size = 1;
    for &x in picked.iter() {
        for j in 0..size {
            shifts[size + j] = shifts[j].wrapping_add(x);
            shifts[2 * size + j] = shifts[j].wrapping_sub(x);
        }
        size *= 3;
    }
    let mut good = Vec::new();
    for &x in choices {
        if shifts[..size]
            .iter()
            .any(|&v| table[index(v.wrapping_add(x))])
        {
            continue;
        }
        picked.push(x);
        // A failed subset already has a collision. Keep earlier survivors.
        if extend(table, picked, &good, goal, counts, stop_at_goal) {
            return true;
        }
        picked.pop();
        good.push(x);
    }
    false
}

/// In keep14 mode count all completions to width 18. Otherwise stop
/// after finding the first detector of the requested width.
pub fn check(rows: &[u64], goal: usize, start: usize, end: usize, keep14: bool) {
    let removed = if keep14 { 4 } else { 3 };
    let mut histogram = std::collections::BTreeMap::<u64, u64>::new();
    // Normalize all columns so the first row is negative. Negate that
    // entire row in the input first to reproduce the discovery ordering.
    let types: Vec<_> = (0..512).map(|i| column(1023 ^ (2 * i + 1))).collect();
    let original: Vec<_> = (0..WIDTH)
        .map(|j| {
            let mut code = 0;
            for i in 1..10 {
                code |= (((rows[i] ^ rows[0]) >> j) as usize & 1) << (i - 1);
            }
            types[code]
        })
        .collect();
    let mut table = vec![false; 2 * RADIX];
    let mut counts = [0u64; 5];
    let mut tested = 0;
    for drop in (0usize..1 << WIDTH)
        .filter(|d| d.count_ones() == removed)
        .skip(start)
        .take(end - start)
    {
        tested += 1;
        let fixed: Vec<_> = original
            .iter()
            .enumerate()
            .filter_map(|(j, &x)| (drop & (1 << j) == 0).then_some(x))
            .collect();
        if !core(&fixed, &mut table) {
            assert!(!keep14, "the input must be a detector in --keep14 mode");
            continue;
        }
        let mut picked = Vec::new();
        let before = counts[goal];
        if extend(&table, &mut picked, &types, goal, &mut counts, !keep14) {
            println!("drop={drop}");
            for i in 0..10 {
                println!(
                    "{}",
                    fixed
                        .iter()
                        .chain(&picked)
                        .map(|&v| if (ZERO.wrapping_add(v) >> (6 * i)) & 63 == 33 {
                            '+'
                        } else {
                            '-'
                        })
                        .collect::<String>()
                );
            }
            break;
        }
        if keep14 {
            *histogram.entry(counts[goal] - before).or_insert(0) += 1;
        }
    }
    if keep14 {
        println!("keep14 range={start}..{end} tested={tested}/3060 histogram={histogram:?} levels={counts:?}");
        return;
    }
    println!(
        "add={goal} range={start}..{end} tested={tested} levels={:?}",
        &counts[..=goal]
    );
}
