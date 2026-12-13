#!/bin/bash
# Run all ten Rust partitions and preserve a fail-closed evidence bundle.
set -euo pipefail
cd "$(dirname "$0")"
if [[ $# != 1 || -z $1 || $1 == -* ]]; then echo "usage: $0 NEW_OUTPUT_DIRECTORY" >&2; exit 1; fi
out=$1
if [[ -e $out ]]; then echo "refusing to overwrite existing path: $out" >&2; exit 1; fi
mkdir "$out"
rust_bin="$out/enum-rust"
rustc --edition=2021 -C opt-level=3 -C target-cpu=native -C lto=fat \
  -C codegen-units=1 -C panic=abort -o "$rust_bin" enum.rs
cp enum.rs "$out/enum.rs"
{
  echo "source_commit=$(git rev-parse HEAD 2>/dev/null || echo unavailable)"
  echo "source_rust_sha256=$(shasum -a 256 enum.rs | awk '{print $1}')"
  echo "started_utc=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "command=enum-rust 8 14 --maxsol 1 --split 10 --part PART --splitdepth 6 --canondepth 8 --report 99999"
  rustc --version --verbose
  uname -a
} >"$out/environment.txt"
pids=()
trap 'for pid in "${pids[@]}"; do kill "$pid" 2>/dev/null || true; done; wait 2>/dev/null || true; exit 130' HUP INT TERM
for part in {0..9}; do
  "$rust_bin" 8 14 --maxsol 1 --split 10 --part "$part" --splitdepth 6 \
    --canondepth 8 --report 99999 >"$out/part-$part.log" 2>&1 &
  pids+=("$!")
done
status=0
for pid in "${pids[@]}"; do wait "$pid" || status=1; done
[[ $status == 0 ]] || { echo "Rust partition failed" >&2; exit 1; }
python3 check_partition_logs.py --engine rust "$out"/part-*.log >"$out/CHECK.txt"
date -u +finished_utc=%Y-%m-%dT%H:%M:%SZ >>"$out/environment.txt"
shasum -a 256 "$out"/enum-rust "$out"/enum.rs "$out"/part-*.log \
  "$out/environment.txt" "$out/CHECK.txt" >"$out/SHA256SUMS"
tail -1 "$out/CHECK.txt"
echo "Rust audit bundle written to $out"
