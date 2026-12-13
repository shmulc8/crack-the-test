#!/bin/bash
# Fast Rust controls for the exhaustive enumerator.
set -euo pipefail
cd "$(dirname "$0")"

tmp_dir=$(mktemp -d "${TMPDIR:-/tmp}/crack-enum-audit.XXXXXX")
plain_bin="$tmp_dir/enum-rust"
rust_tests="$tmp_dir/enum-rust-tests"
trap 'rm -f "$plain_bin" "$rust_tests"; rmdir "$tmp_dir" 2>/dev/null || true' EXIT HUP INT TERM

rustc --edition=2021 --test -C opt-level=2 -o "$rust_tests" enum.rs
"$rust_tests"
rustc --edition=2021 -C opt-level=3 -C target-cpu=native -C panic=abort -o "$plain_bin" enum.rs
python3 reference_check.py "$plain_bin"

echo "RUST ENUMERATOR AUDIT CONTROLS PASSED"
