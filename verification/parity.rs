//! First solve the support equations mod 2. Then solve for negative
//! positions mod 2 on this support and check the integer equations.
type Mask = u64;
fn bit(i: usize) -> Mask {
    1u64 << i
}
fn first(x: Mask) -> usize {
    x.trailing_zeros() as usize
}
fn weight(x: Mask) -> u32 {
    x.count_ones()
}
struct System {
    pivot: [Mask; 63],
    combination: [Mask; 63],
    kernel: [Mask; 63],
    dim: usize,
}
impl System {
    fn new(columns: &[Mask], mut allowed: Mask) -> Self {
        let mut s = Self {
            pivot: [0; 63],
            combination: [0; 63],
            kernel: [0; 63],
            dim: 0,
        };
        while allowed != 0 {
            let j = first(allowed);
            allowed &= allowed - 1;
            let mut v = columns[j];
            let mut x = bit(j);
            while v != 0 {
                let i = first(v);
                if s.pivot[i] == 0 {
                    s.pivot[i] = v;
                    s.combination[i] = x;
                    break;
                }
                v ^= s.pivot[i];
                x ^= s.combination[i];
            }
            if v == 0 {
                s.kernel[s.dim] = x;
                s.dim += 1;
            }
        }
        s
    }
    fn solve(&self, mut rhs: Mask) -> Option<Mask> {
        let mut x = 0;
        while rhs != 0 {
            let i = first(rhs);
            if self.pivot[i] == 0 {
                return None;
            }
            x ^= self.combination[i];
            rhs ^= self.pivot[i];
        }
        Some(x)
    }
}
/// Enumerate one orientation of each pair of nonzero ternary relations.
/// The two masks are their negative and positive positions respectively.
/// A callback returning false stops the search.
pub fn visit(rows: &[u64], n: usize, mut emit: impl FnMut(u64, u64) -> bool) {
    assert!((1..=63).contains(&rows.len()) && (1..=63).contains(&n));
    let q = rows.len();
    let mut columns = vec![0; n];
    for j in 0..n {
        for i in 0..q {
            if rows[i] & bit(j) != 0 {
                columns[j] |= bit(i);
            }
        }
    }
    let supports = System::new(&columns, bit(n) - 1);
    // Consecutive Gray words differ at the lowest set bit of k.
    // The accumulator must persist across iterations, including skipped supports.
    let mut s = 0;
    for k in 1..bit(supports.dim) {
        s ^= supports.kernel[first(k)];
        let mut half = [0u32; 63];
        let mut rhs = 0;
        for i in 0..q {
            half[i] = weight(rows[i] & s) / 2;
            if half[i] & 1 != 0 {
                rhs |= bit(i);
            }
        }
        let signs = System::new(&columns, s & (s - 1));
        let mut y = match signs.solve(rhs) {
            Some(v) => v,
            None => continue,
        };
        for j in 0..bit(signs.dim) {
            if j != 0 {
                y ^= signs.kernel[first(j)];
            }
            let mut i = 0;
            while i < q && weight(rows[i] & y) == half[i] {
                i += 1;
            }
            if i == q && !emit(y, s ^ y) {
                return;
            }
        }
    }
}

pub fn collision(rows: &[Mask], n: usize) -> Option<(u64, u64)> {
    let mut answer = None;
    visit(rows, n, |a, b| {
        answer = Some((a, b));
        false
    });
    answer
}
