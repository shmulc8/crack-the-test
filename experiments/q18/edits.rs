//! Exhaust all changes to at most four individual cells of the near miss.
//! The two-row replacement result covers edits on fewer than three rows.
use super::{parity, FULL, WIDTH};

struct Options {
    flips: Vec<u64>,
    // For each flip, bits mark the relations this row still ties.
    hits: Vec<Vec<u64>>,
    // Transpose, for checking all choices of the last row together.
    blocked: Vec<Vec<u64>>,
}
impl Options {
    fn new(row: u64, weight: u32, rel: &[(u64, u64)], last: bool) -> Self {
        let flips: Vec<_> = (1..=FULL).filter(|v| v.count_ones() == weight).collect();
        let mut hits = Vec::new();
        let mut blocked = Vec::new();
        if last {
            blocked = vec![vec![0; rel.len()]; flips.len().div_ceil(64)]
        } else {
            hits = vec![vec![0; rel.len().div_ceil(64)]; flips.len()]
        }
        for (i, &f) in flips.iter().enumerate() {
            for (j, &(a, b)) in rel.iter().enumerate() {
                if (a & (row ^ f)).count_ones() == (b & (row ^ f)).count_ones() {
                    if last {
                        blocked[i / 64][j] |= 1 << (i % 64)
                    } else {
                        hits[i][j / 64] |= 1 << (j % 64)
                    }
                }
            }
        }
        Self {
            flips,
            hits,
            blocked,
        }
    }
}
// Each row option retains the intersection with the still-tied relations.
// At the final row the transposed masks check 64 choices in parallel.
fn walk(opts: &[Options], live: &[u64], picked: &mut Vec<u64>, emit: &mut impl FnMut(&[u64])) {
    let opt = &opts[0];
    if opts.len() == 1 {
        for (i, masks) in opt.blocked.iter().enumerate() {
            let n = 64.min(opt.flips.len() - 64 * i);
            let mut left = u64::MAX >> (64 - n);
            for (k, &w) in live.iter().enumerate() {
                let mut x = w;
                while x != 0 {
                    left &= !masks[64 * k + x.trailing_zeros() as usize];
                    if left == 0 {
                        break;
                    }
                    x &= x - 1;
                }
                if left == 0 {
                    break;
                }
            }
            while left != 0 {
                picked.push(opt.flips[64 * i + left.trailing_zeros() as usize]);
                emit(picked);
                picked.pop();
                left &= left - 1;
            }
        }
        return;
    }
    let mut next = vec![0; live.len()];
    for (i, h) in opt.hits.iter().enumerate() {
        for ((z, &u), &v) in next.iter_mut().zip(live).zip(h) {
            *z = u & v;
        }
        picked.push(opt.flips[i]);
        walk(&opts[1..], &next, picked, emit);
        picked.pop();
    }
}
pub fn check(rows: &[u64]) {
    for k in 3..=4 {
        let mut tested = [0u64; 5];
        let mut winners = [0u64; 5];
        for drop in (1u32..1024).filter(|d| d.count_ones() == k) {
            let ids: Vec<_> = (0..10).filter(|&i| drop & (1 << i) != 0).collect();
            // The first row still present becomes the all-positive pivot.
            let pivot = rows[drop.trailing_ones() as usize];
            let mut fixed: Vec<_> = (0..10)
                .filter(|&i| drop & (1 << i) == 0)
                .map(|i| rows[i] ^ pivot)
                .collect();
            fixed[0] = FULL;
            let mut rel = Vec::new();
            parity::visit(&fixed, WIDTH, |a, b| {
                rel.push((a, b));
                true
            });
            let mut live = vec![u64::MAX; rel.len().div_ceil(64)];
            if rel.len() % 64 != 0 {
                *live.last_mut().unwrap() >>= 64 - rel.len() % 64;
            }
            // One edit per row, with an optional second edit on one of
            // three rows. Put that row last for the transposed lookup.
            for double in
                std::iter::once(None).chain(ids.iter().copied().filter(|_| k == 3).map(Some))
            {
                let mut order = ids.clone();
                order.sort_by_key(|&r| Some(r) == double);
                let n = ids.len() + usize::from(double.is_some());
                let opts: Vec<_> = order
                    .iter()
                    .enumerate()
                    .map(|(i, &r)| {
                        Options::new(
                            rows[r] ^ pivot,
                            if Some(r) == double { 2 } else { 1 },
                            &rel,
                            i + 1 == ids.len(),
                        )
                    })
                    .collect();
                tested[n] += opts.iter().map(|o| o.flips.len() as u64).product::<u64>();
                walk(&opts, &live, &mut Vec::new(), &mut |changes| {
                    winners[n] += 1;
                    let mut edits = Vec::new();
                    for (&row, &mask) in order.iter().zip(changes) {
                        for j in 0..WIDTH {
                            if mask & (1 << j) != 0 {
                                edits.push((row + 1, j + 1));
                            }
                        }
                    }
                    edits.sort_unstable();
                    println!("edits={edits:?}");
                });
            }
        }
        for n in k as usize..=4 {
            println!(
                "rows={k} edits={n} tested={} detectors={}",
                tested[n], winners[n]
            );
        }
    }
}
