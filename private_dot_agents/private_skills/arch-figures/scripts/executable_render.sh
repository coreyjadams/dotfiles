#!/bin/bash
# Build <name>.tex; write ../<name>.pdf and a PNG preview ../<name>.png. Usage: ./render.sh <name>
set -e
latexmk -pdf -interaction=nonstopmode -halt-on-error "$1.tex" > "$1.build.log" 2>&1 || { grep -n "^!" -A6 "$1.log" | head -30; exit 1; }
cp "$1.pdf" ../
sips -s format png -Z 2400 "$1.pdf" --out "../$1.png" >/dev/null
rm -f "$1".aux "$1".fls "$1".fdb_latexmk "$1".build.log "$1".log
