#!/bin/sh
set -eu
cd "$(dirname "$0")"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
anc="$temp/source/anc"
mkdir -p "$anc/lean" "$anc/q18" "$temp/check"
cp main.tex "$temp/source/"
cp ../*.rs ../*.py ../six.csv "$anc/"
# The repository also has browser demos and a PDF, distributed separately.
sed -n '/^## Reproduction/,$p' ../README.md >"$anc/README.md"
cp -R ../records ../certificates "$anc/"
cp ../../../matrices/beta_Q15_le_9.txt ../../../matrices/beta_Q17_le_10.txt \
   ../../../matrices/beta_Q18_le_10.txt ../../../matrices/M17_le_9.txt \
   ../../../matrices/M14_le_8.txt ../../../matrices/M16_le_9.txt \
   ../../paired-rows/seeds/beta_Q19_le_11.txt "$anc/certificates/"
cp ../../finite-bounds/near_Q16_pairs.txt "$anc/certificates/near448.txt"
cp ../lean/*.lean ../lean/lean-toolchain ../lean/*.py "$anc/lean/"
cp ../../q18/*.rs ../../q18/*.py ../../q18/catalogue.txt "$anc/q18/"
sed -e 's|../../matrices/|../certificates/|g' -e 's|../paired-rows/seeds/|../certificates/|g' \
    -e 's|](../q16/|](../|g' -e 's|\[Step through the four changes\](four-changes.html)|Use the four changes below|' \
    ../../q18/README.md >"$anc/q18/README.md"
cp ../../../verification/parity.rs "$anc/q18/"
sed 's|../../verification/parity.rs|parity.rs|' ../../q18/repair.rs >"$anc/q18/repair.rs"
cp -R ../../q18/records ../../q18/seeds "$anc/q18/"
cp ../../../matrices/beta_Q15_le_9.txt "$anc/q18/seeds/cohen.txt"
find "$anc" -name .DS_Store -delete
(cd "$temp/source" && COPYFILE_DISABLE=1 tar -czf "$temp/arxiv.tar.gz" main.tex anc)
(cd "$temp/check" && tar -xzf "$temp/arxiv.tar.gz"
  for pass in 1 2 3; do
    pdflatex -halt-on-error -interaction=nonstopmode main.tex >build.log || {
      tail -30 build.log; exit 1;
    }
  done
  if grep -E 'LaTeX Warning|Overfull|undefined references|undefined citations' build.log; then
    exit 1
  fi
  grep 'Output written' build.log
  cd anc
  python3 reproduce.py
  python3 check_records.py
  python3 controls.py
  python3 q18/verify.py
  python3 lean/check.py
  python3 q18/blockers.py --lean --z3
)
cp "$temp/check/main.pdf" main.pdf
cp "$temp/arxiv.tar.gz" arxiv.tar.gz
