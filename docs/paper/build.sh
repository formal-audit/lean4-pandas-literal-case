#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
export SOURCE_DATE_EPOCH=1798416000 FORCE_SOURCE_DATE=1 TZ=UTC
out=.lake/paper
mkdir -p "$out"
rsvg-convert --format=pdf docs/figures/example.svg > "$out/example.pdf"
for pass in 1 2 3; do
  pdflatex -halt-on-error -interaction=nonstopmode -output-directory="$out" docs/paper/main.tex > "$out/pass-$pass.txt" || {
    tail -40 "$out/pass-$pass.txt"
    exit 1
  }
done
if grep -E 'undefined references|undefined citations|Overfull|LaTeX Warning|Package .* Warning' "$out/main.log"; then
  exit 1
fi
printf 'Manuscript built in %s/main.pdf\n' "$out"
