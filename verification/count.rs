//! Exact meet-in-the-middle count. Each half contains at most 15
//! columns, so the biased sums occupy disjoint five-bit fields.
use std::cmp::Ordering;
#[derive(Clone, Copy, Eq, PartialEq)]
struct Sig {
    a: u64,
    b: u32,
}
impl Ord for Sig {
    fn cmp(&self, o: &Self) -> Ordering {
        self.a.cmp(&o.a).then(self.b.cmp(&o.b))
    }
}
impl PartialOrd for Sig {
    fn partial_cmp(&self, o: &Self) -> Option<Ordering> {
        Some(self.cmp(o))
    }
}
fn pack(sums: &[i32], q: usize) -> Sig {
    let mut s = Sig { a: 0, b: 0 };
    for j in 0..q.min(12) {
        s.a |= ((sums[j] + 15) as u64) << (5 * j);
    }
    for j in 12..q {
        s.b |= ((sums[j] + 15) as u32) << (5 * (j - 12));
    }
    s
}
pub fn count(w: &[Vec<i32>]) -> u64 {
    let n = w[0].len();
    let q = w.len();
    assert!(n <= 30 && q <= 16);
    let nl = ((n + 1) / 2).min(15);
    let nr = n - nl;
    let size_l = 3usize.pow(nl as u32);
    let size_r = 3usize.pow(nr as u32);
    let mut tab = Vec::with_capacity(size_l);
    let mut sums = vec![0i32; q];
    for j in 0..q {
        for i in 0..nl {
            sums[j] -= w[j][i];
        }
    }
    let mut dg = vec![0u8; nl];
    for idx in 0..size_l {
        tab.push(pack(&sums, q));
        if idx + 1 == size_l {
            break;
        }
        let mut i = 0;
        while dg[i] == 2 {
            dg[i] = 0;
            for j in 0..q {
                sums[j] -= 2 * w[j][i];
            }
            i += 1;
        }
        dg[i] += 1;
        for j in 0..q {
            sums[j] += w[j][i];
        }
    }
    tab.sort_unstable();
    for j in 0..q {
        sums[j] = 0;
        for i in nl..n {
            sums[j] += w[j][i];
        }
    }
    dg.fill(0);
    let mut matches: u64 = 0;

    for idx in 0..size_r {
        let want = pack(&sums, q);
        let lo = tab.partition_point(|e| *e < want);
        if lo < size_l && tab[lo] == want {
            // Include every left vector with this signature, even when
            // the matrix has repeated columns.
            let multiplicity = tab[lo..].partition_point(|e| *e == want);
            matches += multiplicity as u64;
        }
        if idx + 1 == size_r {
            break;
        }
        let mut i = 0;
        while dg[i] == 2 {
            dg[i] = 0;
            for j in 0..q {
                sums[j] += 2 * w[j][nl + i];
            }
            i += 1;
        }
        dg[i] += 1;
        for j in 0..q {
            sums[j] -= w[j][nl + i];
        }
    }
    matches.checked_sub(1).expect("zero vector missing")
}
