use super::*;
fn direct(w: &Matrix, target: Option<u64>) -> u64 {
    let mut count = 0;
    for mut code in 0..3usize.pow(w.n as u32) {
        let mut sums = vec![0i32; w.rows.len()];
        let mut nonzero = false;
        for j in 0..w.n {
            let z = (code % 3) as i32 - 1;
            code /= 3;
            nonzero |= z != 0;
            for (i, r) in w.rows.iter().enumerate() {
                sums[i] += z * if r >> j & 1 == 1 { 1 } else { -1 };
            }
        }
        let equal = match target {
            Some(c) => sums
                .iter()
                .enumerate()
                .all(|(i, &v)| v == if c >> i & 1 == 1 { 1 } else { -1 }),
            None => nonzero && sums.iter().all(|&v| v == 0),
        };
        count += u64::from(equal);
    }
    count
}
#[test]
fn counts_and_preimages_match_direct() {
    let mut rng = Random::new(17);
    for n in 1..=6 {
        for q in 1..=4 {
            for _ in 0..12 {
                let w = Matrix {
                    n,
                    rows: (0..q).map(|_| rng.next() & ((1 << n) - 1)).collect(),
                };
                let expected = direct(&w, None);
                assert_eq!(w.count(u64::MAX), expected);
                assert_eq!(w.detects(), expected == 0);
                for limit in [0, 1, 2, 5] {
                    let value = w.count(limit);
                    assert_eq!(value.min(limit + 1), expected.min(limit + 1));
                }
                for c in 0..1 << q {
                    assert_eq!(preimages(&w, c, u64::MAX), direct(&w, Some(c)));
                }
            }
        }
    }
}
#[test]
fn known_count() {
    let w = Matrix {
        n: 6,
        rows: vec![63],
    };
    assert_eq!(w.count(u64::MAX), 140);
}
#[test]
fn circulant_columns_are_rotations() {
    let w = circulate(0x1357, 0x2468);
    assert_eq!(w.rows.len(), 15);
    assert_eq!(w.n, 30);
    for j in 0..15 {
        for i in 0..15 {
            assert_eq!((w.rows[i] >> j) & 1, (0x1357 >> ((i + j) % 15)) & 1);
            assert_eq!((w.rows[i] >> (15 + j)) & 1, (0x2468 >> ((i + j) % 15)) & 1);
        }
    }
    assert!(canonical_rotation(0));
    assert!(!canonical_rotation(32767));
}
