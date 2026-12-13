//! Check sign and binary matrices, with optional exact kernel multiplicity.
#![forbid(unsafe_code)]
#[path = "verification/count.rs"]
mod count;
#[path = "verification/parity.rs"]
mod parity;

fn verify(text: &str, detailed: bool) -> Result<bool, String> {
    let rows: Vec<_> = text
        .lines()
        .map(str::trim)
        .filter(|l| !l.is_empty() && !l.starts_with('#'))
        .collect();
    let q = rows.len();
    let n = rows.first().ok_or("empty matrix")?.len();
    let sign = matches!(rows[0].as_bytes()[0], b'+' | b'-');
    let alphabet = if sign { b"+-" } else { b"01" };
    if n > 63
        || q > 63
        || rows
            .iter()
            .any(|r| r.len() != n || !r.bytes().all(|x| alphabet.contains(&x)))
    {
        return Err(
            "expected a rectangular sign or binary matrix with 1..63 rows and columns".into(),
        );
    }
    // Normalize sign columns to make the first row all positive.
    // Thereafter the first measurement gives weight, and differences
    // from that measurement give the binary masks of the other rows.
    let masks: Vec<u64> = rows
        .iter()
        .enumerate()
        .map(|(i, r)| {
            r.bytes().enumerate().fold(0, |m, (j, c)| {
                let set = if sign {
                    i == 0 || c != rows[0].as_bytes()[j]
                } else {
                    c == b'1'
                };
                m | ((set as u64) << j)
            })
        })
        .collect();
    if detailed && (n > 30 || q > 16) {
        return Err("--count supports up to 16 rows and 30 columns".into());
    }
    let collision = parity::collision(&masks, n);
    if detailed {
        let w: Vec<Vec<i32>> = rows
            .iter()
            .map(|r| {
                r.bytes()
                    .map(|x| match x {
                        b'+' | b'1' => 1,
                        b'-' => -1,
                        _ => 0,
                    })
                    .collect()
            })
            .collect();
        let nulls = count::count(&w);
        println!("nonzero ternary kernel vectors: {nulls}");
        if (nulls > 0) != collision.is_some() {
            return Err("parity and integer counts disagree".into());
        }
        // One signed relation and its negative correspond to 2^(n-s)
        // unordered pairs, where s is the size of their common support.
        if (1..=1_000_000).contains(&nulls) {
            let mut signed = 0u64;
            let mut pairs = 0u64;
            let mut shortest = n;
            parity::visit(&masks, n, |a, b| {
                let s = (a | b).count_ones() as usize;
                signed += 2;
                pairs += 1u64 << (n - s);
                shortest = shortest.min(s);
                true
            });
            if signed != nulls {
                return Err("kernel multiplicities disagree".into());
            }
            println!("unresolved unordered pairs: {pairs}");
            println!("shortest collision distance: {shortest}");
        }
    }
    if let Some((x, y)) = collision {
        println!("INVALID: collision between normalized subsets {x} and {y}");
        return Ok(false);
    }
    if sign {
        println!("VALID certificate: beta(Q_{n}) <= {q}");
    } else {
        println!("VALID certificate: M({n}) <= {q}");
    }
    Ok(true)
}
fn run() -> Result<bool, String> {
    let args: Vec<_> = std::env::args().skip(1).collect();
    let (path, detailed) = match args.as_slice() {
        [path] => (path, false),
        [flag, path] if flag == "--count" => (path, true),
        _ => return Err("usage: verify [--count] MATRIX".into()),
    };
    verify(
        &std::fs::read_to_string(path).map_err(|e| e.to_string())?,
        detailed,
    )
}
fn main() {
    std::process::exit(match run() {
        Ok(true) => 0,
        Ok(false) => 1,
        Err(e) => {
            eprintln!("{e}");
            2
        }
    });
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn parity_matches_direct_subset_sums() {
        for value in 0u64..(1 << 15) {
            let rows = [value & 31, value >> 5 & 31, value >> 10];
            let mut seen = std::collections::HashSet::new();
            let distinct = (0..32u64).all(|x| seen.insert(rows.map(|r| (r & x).count_ones())));
            let collision = parity::collision(&rows, 5);
            assert_eq!(collision.is_none(), distinct, "{rows:?}");
            if let Some((x, y)) = collision {
                assert_ne!(x, y);
                for r in rows {
                    assert_eq!((r & x).count_ones(), (r & y).count_ones());
                }
            }
        }
    }
    #[test]
    fn kernel_count_includes_repeated_sums() {
        assert_eq!(count::count(&[vec![1; 6]]), 140);
        assert_eq!(count::count(&[vec![0; 6]]), 728);
        assert_eq!(count::count(&[vec![1, -1], vec![1, 1]]), 0);
    }
    #[test]
    fn reject_bad_inputs() {
        for text in ["", "##", "1\n0+", "01\n1", "+-\n01"] {
            assert!(verify(text, false).is_err());
        }
    }
}
