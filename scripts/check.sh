#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export OPENBLAS_NUM_THREADS=1
python -W error experiments/reproduce.py | diff -u docs/output/reproduction.txt -
python -W error -m unittest discover -s experiments -v
python experiments/figure.py | diff -u docs/figures/example.svg -
python scripts/check_sync.py
