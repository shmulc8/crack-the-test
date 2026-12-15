#!/bin/sh
# Build the manuscript, then compile and check the actual distribution.
set -eu
cd "$(dirname "$0")"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
q16=../experiments/q16
q18=../experiments/q18
anc="$temp/source/anc"
mkdir -p "$anc/lean" "$anc/q18" "$anc/verification" "$temp/check"
mkdir -p "$anc/finite"
for file in verify.py fourier.py orbit.py ball.py ellipsoid.py harmonic.py lift.py test_fourier.py \
    witnesses.csv ternary_5x11.txt ternary_6x14.txt; do
  cp "../experiments/finite-bounds/$file" "$anc/finite/"
done
cp calculations.tex "$anc/"
(cd "$anc"
  for pass in 1 2 3; do
    pdflatex -halt-on-error -interaction=nonstopmode calculations.tex >calculations.build || {
      tail -30 calculations.build; exit 1;
    }
  done
  if grep -E 'Warning|Overfull' calculations.build; then exit 1; fi
  grep 'Output written' calculations.build
  rm calculations.build calculations.log calculations.out calculations.aux
)
cp main.tex references.bib "$temp/source/"
cp check_matrices.py supplement.md ../LICENSE "$anc/"
cp "$q16"/*.rs "$q16"/*.py "$q16"/six.csv "$anc/"
cat verification.md >"$anc/README.md"
sed -n '/^## Reproduction/,$p' "$q16/README.md" >>"$anc/README.md"
cp -R "$q16/records" "$q16/certificates" "$anc/"
cp ../matrices/beta_Q*.txt ../matrices/M14_le_8.txt ../matrices/M16_le_9.txt \
   ../matrices/M17_le_9.txt ../experiments/paired-rows/seeds/beta_Q19_le_11.txt \
   "$anc/certificates/"
cp ../experiments/finite-bounds/near_Q16_pairs.txt "$anc/certificates/near448.txt"
cp "$q16"/lean/*.lean "$q16"/lean/lean-toolchain "$q16"/lean/*.py "$anc/lean/"
cp "$q18"/*.rs "$q18"/*.py "$q18/catalogue.txt" "$anc/q18/"
sed -e 's|../../matrices/|../certificates/|g' -e 's|../paired-rows/seeds/|../certificates/|g' \
    -e 's|](../q16/|](../|g' -e 's|\[Step through the four changes\](four-changes.html)|Use the four changes below|' \
    "$q18/README.md" >"$anc/q18/README.md"
cp ../verify.rs "$anc/"
cp ../verification/*.rs "$anc/verification/"
mkdir -p "$anc/q19"
sed 's|../../verification/parity.rs|../verification/parity.rs|' ../experiments/q19/odd.rs >"$anc/q19/odd.rs"
sed 's|../../verification/parity.rs|../verification/parity.rs|' "$q18/repair.rs" >"$anc/q18/repair.rs"
cp -R "$q18/records" "$q18/seeds" "$anc/q18/"
cp ../matrices/beta_Q15_le_9.txt "$anc/q18/seeds/cohen.txt"
find "$anc" -name .DS_Store -delete
# Include the compiled bibliography so the archive needs only pdfLaTeX.
(cd "$temp/source"
  pdflatex -halt-on-error -interaction=nonstopmode main.tex >build.log || {
    tail -30 build.log; exit 1;
  }
  bibtex main >bib.log || { cat bib.log; exit 1; }
  if grep -E 'Warning--|error message' bib.log; then exit 1; fi
  COPYFILE_DISABLE=1 tar -czf "$temp/arxiv.tar.gz" main.tex references.bib main.bbl anc
)
(cd "$temp/check"
  tar -xzf "$temp/arxiv.tar.gz"
  for pass in 1 2 3; do
    pdflatex -halt-on-error -interaction=nonstopmode main.tex >build.log || {
      tail -30 build.log; exit 1;
    }
  done
  if grep -E 'Warning|Overfull|undefined references|undefined citations' build.log; then exit 1; fi
  grep 'Output written' build.log
  cd anc
  for pass in 1 2 3; do
    pdflatex -halt-on-error -interaction=nonstopmode calculations.tex >calculations.build || {
      tail -30 calculations.build; exit 1;
    }
  done
  if grep -E 'Warning|Overfull' calculations.build; then exit 1; fi
  python3 check_matrices.py
  (cd finite && python3 test_fourier.py && python3 verify.py)
  rustc --edition=2021 -O verify.rs -o verify
  for matrix in certificates/beta_Q*.txt certificates/M*.txt; do
    ./verify "$matrix"
    ./verify --count "$matrix"
  done
  python3 reproduce.py
  python3 check_records.py
  python3 controls.py
  python3 q18/verify.py
  rustc --edition=2021 -O q19/odd.rs -o odd19
  ./odd19
  python3 lean/check.py
  python3 q18/blockers.py --lean --z3
)
python3 preflight.py "$temp/arxiv.tar.gz" "$temp/check/build.log" "$temp/metadata.txt"
cp "$anc/calculations.pdf" calculations.pdf
cp "$temp/metadata.txt" metadata.txt
cp "$temp/check/main.pdf" main.pdf
cp "$temp/arxiv.tar.gz" arxiv.tar.gz
