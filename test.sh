#!/bin/sh
# Verify published certificates and exercise the positive and negative controls.
set -eu
cd "$(dirname "$0")"
frontier_dir=$(mktemp -d "${TMPDIR:-/tmp}/crack-test.XXXXXX")
trap 'rm -rf "$frontier_dir"' EXIT HUP INT TERM
build="${CARGO_TARGET_DIR:-target}/release"
verify_bin="$build/verify"
broken_m14="$frontier_dir/broken-m14"
broken_27="$frontier_dir/broken-27"
empty_matrix="$frontier_dir/empty"
enum_bin="$build/enumerate"
sample_log="$frontier_dir/sample"
duplicate_log="$frontier_dir/duplicate"
sa_bin="$build/search"
python3 sync_results.py --check
python3 paper/check_matrices.py
cargo build --locked --release --bins
cargo test --locked --release --bins --quiet

for m in matrices/beta_Q15_le_9.txt matrices/beta_Q17_le_10.txt matrices/beta_Q18_le_10.txt matrices/beta_Q24_le_13.txt \
         matrices/beta_Q26_le_14.txt matrices/beta_Q29_le_15.txt; do
  echo "== $m"
  "$verify_bin" --count "$m" >"$sample_log"
  tail -2 "$sample_log"
done

echo "== exact kernel multiplicity control (1x6 all-plus matrix)"
printf '%s\n' '++++++' >"$empty_matrix"
if "$verify_bin" --count "$empty_matrix" >"$sample_log"; then
  echo "FAIL: Rust verifier accepted an all-plus 1x6 matrix"; exit 1
else
  status=$?
  [ "$status" -eq 1 ] || { echo "FAIL: Rust verifier crashed on multiplicity control"; exit 1; }
fi
# Independently enumerating ternary vectors gives 141 zero-sum assignments,
# including the all-zero vector: the checker must report exactly 140.
grep -q '^nonzero ternary kernel vectors: 140$' "$sample_log"
: >"$empty_matrix"

echo "== matrices/M14_le_8.txt (weighing certificate for M(14) <= 8)"
"$verify_bin" matrices/M14_le_8.txt
"$verify_bin" matrices/M15_le_9.txt
"$verify_bin" matrices/M16_le_9.txt
"$verify_bin" matrices/M17_le_9.txt
"$verify_bin" matrices/M23_le_12.txt
echo "== Q16 certificates, partition records and positive controls"
python3 experiments/q16/reproduce.py
python3 experiments/q16/check_records.py
python3 experiments/q16/controls.py
python3 experiments/q18/verify.py
echo "== negative control (duplicated coin => two subsets must share a sum)"
awk '{ print $0 substr($0,1,1) }' matrices/M14_le_8.txt > "$broken_m14"
if "$verify_bin" "$broken_m14" >/dev/null 2>&1; then echo "FAIL: weighing verifier accepted a broken certificate"; exit 1; fi
echo "weighing verifier correctly rejects it"

echo "== negative control (duplicated column => kernel vector must be found)"
awk '{ print substr($0,1,1) $0 }' matrices/beta_Q26_le_14.txt > "$broken_27"
if "$verify_bin" "$broken_27" >/dev/null 2>&1; then echo "FAIL: Rust verifier accepted a broken matrix"; exit 1; fi
echo "invalid matrix rejected"
echo "== negative control (empty matrix must be rejected)"
if "$verify_bin" "$empty_matrix" >/dev/null 2>&1; then echo "FAIL: Rust verifier accepted an empty matrix"; exit 1; fi
echo "invalid matrix rejected"
echo "== enumerator controls and fail-closed partition validation"
"$enum_bin" 3 4 --maxsol 1 --report 99999 >"$sample_log"
grep -q '^solutions found: 0$' "$sample_log"
"$enum_bin" 4 4 --maxsol 1 --report 99999 >"$sample_log"
grep -q '^solutions found: 1$' "$sample_log"
if "$enum_bin" 8 13 --split 10 --part 10 --splitdepth 6 --maxsol 1 >/dev/null 2>&1; then
  echo "FAIL: enumerator accepted an out-of-range partition"; exit 1
fi
"$enum_bin" 8 13 --maxsol 1 --report 99999 >"$sample_log"
extension_output=$(python3 enumerate/verify_extensions.py "$sample_log" 8 13)
printf '%s\n' "$extension_output" | grep -q '^SAMPLE PASS:'
if python3 enumerate/verify_extensions.py "$sample_log" 8 13 --expect-complete 2 >/dev/null 2>&1; then
  echo "FAIL: extension checker accepted an incomplete classification"; exit 1
fi
printf '%s\n' \
  'SOLUTION #1: types 0 1 2 5' \
  'SOLUTION #2: types 0 1 2 5' \
  'SOLUTION #3: types 0 1 2 5' \
  'SOLUTION #4: types 0 1 2 5' >"$duplicate_log"
if python3 enumerate/verify_extensions.py "$duplicate_log" 4 4 --expect-complete 4 >/dev/null 2>&1; then
  echo "FAIL: extension checker accepted duplicate representatives as a complete classification"; exit 1
fi
printf '%s\n' 'SOLUTION #1: types 0 1 2 5' >"$duplicate_log"
python3 enumerate/verify_extensions.py "$duplicate_log" 4 4 --expect-complete 1 >"$sample_log"
grep -q '^CONDITIONAL PASS:' "$sample_log"
printf '%s\n' 'SOLUTION damaged' >>"$duplicate_log"
if python3 enumerate/verify_extensions.py "$duplicate_log" 4 4 >/dev/null 2>&1; then
  echo "FAIL: extension checker silently ignored a malformed solution line"; exit 1
fi
"$enum_bin" 4 5 --maxsol 1 --report 99999 >"$sample_log"
grep -q '^solutions found: 1$' "$sample_log"
echo "enumerator and extension checker controls passed"
echo "== q=9 packing, known-positive prefix, and frontier-driver controls"
q9_control=$(python3 enumerate/q9_positive_control.py matrices/beta_Q15_le_9.txt)
q9_prefix=${q9_control#CANONICAL Q9 CONTROL: }
"$enum_bin" 9 15 --maxsol 1 --report 99999 \
  --prefix "$q9_prefix" >"$sample_log"
grep -q '^solutions found: 1$' "$sample_log"
q9_pivot=$(python3 enumerate/q9_pivot_control.py matrices/beta_Q15_le_9.txt)
q9_pivot_prefix=${q9_pivot#PIVOT CANONICAL Q9 CONTROL: }
"$enum_bin" 9 15 --maxsol 1 --report 99999 --canondepth 15 --pivots \
  --prefix "$q9_pivot_prefix" >"$sample_log"
grep -q '^solutions found: 1$' "$sample_log"
"$enum_bin" 9 15 --maxsol 1 --report 99999 --canondepth 15 --pivots \
    --prefix "$q9_prefix" >"$sample_log"
if grep -q '^solutions found: 1$' "$sample_log"; then
  echo "FAIL: --pivots did not reject the baseline-canonical q9 prefix (pivot group inert at q=9)"; exit 1
fi
echo "q=9 --pivots positive control passed (accepts the O(q,Z)-canonical solution, rejects the baseline-canonical prefix)"
if "$enum_bin" 9 16 --prefix 0,2,1 >/dev/null 2>&1; then
  echo "FAIL: enumerator accepted a non-increasing prefix"; exit 1
fi
python3 enumerate/frontier_run.py "$enum_bin" 4 6 --frontier-depth 3 \
  --workers 2 --source enumerate/enum.rs --output "$frontier_dir/run" >/dev/null
python3 -c 'import json,sys; s=json.load(open(sys.argv[1])); assert s["estimate_available"] and s["estimated_total_nodes"] == 6' \
  "$frontier_dir/run/summary.json"
echo "q=9 and frontier-driver controls passed"
echo "== independent small-instance enumeration, symmetry, and partition controls"
python3 enumerate/reference_check.py "$enum_bin"
echo "== search-tool input validation"
if "$sa_bin" count "$empty_matrix" 4 >/dev/null 2>&1; then
  echo "FAIL: search counter accepted an empty matrix"; exit 1
fi
if "$sa_bin" unknown 4 >/dev/null 2>&1; then
  echo "FAIL: search tool accepted an unknown mode"; exit 1
fi
echo "search-tool input validation passed"
if [ "${CHECK_RUST:-0}" = 1 ]; then
  echo "== independent safe-Rust enumerator controls"
  ./enumerate/rust_controls.sh
fi
echo "== paired rows, projected weighings, and mod-4 verifier controls"
paired=experiments/paired-rows
python3 "$paired/construct.py"
python3 "$paired/ternary.py"
for matrix in "$paired"/seeds/beta_Q22_le_12.txt "$paired"/seeds/beta_Q27_le_14.txt \
              "$paired"/seeds/M21_le_11.txt "$paired"/seeds/M26_le_13.txt; do
  "$verify_bin" "$matrix"
done
python3 experiments/finite-bounds/lift.py
python3 "$paired/check.py" "$verify_bin"
echo "== Fourier lower bounds, optimized paired rows, and Q16 near misses"
finite=experiments/finite-bounds
python3 "$finite/test_fourier.py"
python3 "$finite/compare_mow.py"
python3 experiments/row-pairs/verify_witness.py
python3 "$finite/bounds.py" --verifier "$verify_bin"
python3 "$finite/near.py"
for entry in "$finite/near_Q16_9.txt:2" "$finite/near_Q16_pairs.txt:20" \
             experiments/q16/certificates/near368.txt:16 experiments/q18/seeds/near64.txt:2; do
  file=${entry%:*}
  if "$verify_bin" --count "$file" >"$sample_log"; then
    echo "FAIL: accepted $file"; exit 1
  else
    [ "$?" -eq 1 ] || exit 1
  fi
  grep -q "^nonzero ternary kernel vectors: ${entry#*:}$" "$sample_log"
  case "$file" in
    *near368.txt) grep -q '^unresolved unordered pairs: 368$' "$sample_log";;
    *near64.txt) grep -q '^unresolved unordered pairs: 64$' "$sample_log";;
  esac
done
echo "ALL CHECKS PASSED"
