#!/bin/sh
set -eu
cd "$(dirname "$0")"
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
mkdir -p "$temp/source/anc" "$temp/check"
cp main.tex "$temp/source/"
for file in verify.py fourier.py orbit.py ball.py ellipsoid.py harmonic.py lift.py test_fourier.py \
    witnesses.csv ternary_5x11.txt ternary_6x14.txt; do
  cp "../experiments/finite-bounds/$file" "$temp/source/anc/"
done
(cd "$temp/source" && COPYFILE_DISABLE=1 tar -czf "$temp/arxiv.tar.gz" main.tex anc)
(cd "$temp/check" && tar -xzf "$temp/arxiv.tar.gz"
  for pass in 1 2 3; do
    pdflatex -halt-on-error -interaction=nonstopmode main.tex > build.log || {
      tail -30 build.log; exit 1;
    }
  done
  if grep -E 'LaTeX Warning|Overfull|undefined references|undefined citations' build.log; then
    exit 1
  fi
  grep 'Output written' build.log
  cd anc
  python3 test_fourier.py
  python3 verify.py
)
cp "$temp/check/main.pdf" main.pdf
cp "$temp/arxiv.tar.gz" arxiv.tar.gz
