#!/bin/sh
set -eu
root=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT
m=${1:-13}
case "$m" in
 13) expected=15286; want="m=13 masks=106470 bases=15286 edges=18 max_edges=2 triangles=0 K4=0 surviving_K4=0";;
 12) expected=21696736; want="m=12 masks=36894 bases=21696736 edges=1396502030 max_edges=4096 triangles=141692 K4=0 surviving_K4=0";;
 *) echo "usage: $0 12|13 [complete-log]" >&2; exit 2;;
esac
test "$#" -le 2 || exit 2
log=${2:-"$temp/bases.log"}
if test "$#" -lt 2; then
  (cd "$root/detect-fast" && cargo run --release --locked -- \
    8 "$m" --threads "${THREADS:-8}" --maxsol 100000000 --report 30) > "$log"
fi
grep -q "^q=8 n=$m: .*canon<=$m," "$log"
grep -q '^DONE in ' "$log"
grep -q "^solutions found: $expected$" "$log"
rustc --edition=2021 -O -C target-cpu=native "$root/holes.rs" -o "$temp/holes"
actual=$("$temp/holes" "$m" "${THREADS:-8}" < "$log")
echo "$actual"
test "$actual" = "$want"
python3 "$root/verify_witness.py"
