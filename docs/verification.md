# Verification

## Replay the mathematics

From the repository root on Linux, install elan, bubblewrap and Python 3.14. The pinned Lean release uses its standard library.

```sh
lake build
lake env lean scripts/Audit.lean | diff -u docs/output/lean.txt -
lake env lake comparator --config=Palomar/comparator.json
```

The [audit](../scripts/Audit.lean) inspects transitive axiom dependencies of every library and Solution declaration, including private helpers. It permits only `propext`, `Quot.sound` and `Classical.choice`. Placeholder warnings belong to the [Challenge](../Palomar/Challenge.lean). [Comparator](../Palomar/comparator.json) reads that interface independently and checks the [Solution](../Palomar/Solution.lean) using Lean and NanoDa. The [recorded audit](output/lean.txt) lists the compared theorems.

## Run the release

Use a fresh environment. The reference platform runs CPython 3.14.10 on Linux x86-64.

```sh
python3.14 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
bash scripts/check.sh
```

The [checks](../scripts/check.sh) compare the [release replay](../experiments/reproduce.py) with its [transcript](output/reproduction.txt), run the regression suite, regenerate the [SVG](figures/example.svg) on standard output, and compare the Challenge, Solution, metadata and [paper map](results.md). The pinned package versions are in [requirements.txt](../requirements.txt). Python assertions must be enabled.

## Verify the alphabet and the release patch

Run `lake env lean scripts/Alphabet.lean | diff -u docs/output/alphabet.txt -` to compare the displayed Lean alphabet with its [transcript](output/alphabet.txt). The [tests](../experiments/test_literal.py) check that same transcript against Python and an explicit simple-fold table, then compare the search relations with actual calls. A temporary copy of the release accessor is patched using `git apply` and loaded without modifying the installed package. Git is required. The [patch](../patches/literal-flags.diff) is specific to the pinned source.

The [release replay](../experiments/reproduce.py) exercises every Unicode scalar in batches for uppercasing and full folding. Its search census concerns the binary languages through length twelve. The tests compare all texts up to length three and patterns up to length two over the formal alphabet.

## Compare Unicode data

For a separate check using the Unicode Character Database, run these commands with a fresh destination. The [reader](../experiments/ucd.py) verifies SHA-256 digests before parsing. It uses every scalar for Python case conversion and tests the simple mapping pairs in both directions with the Arrow kernel. This download is separate from CI.

```sh
mkdir -p .lake/ucd
for name in CaseFolding.txt SpecialCasing.txt UnicodeData.txt
do
  curl -fL "https://www.unicode.org/Public/16.0.0/ucd/$name" -o ".lake/ucd/$name"
done
curl -fL https://www.unicode.org/Public/15.1.0/ucd/CaseFolding.txt -o .lake/ucd/CaseFolding15.txt
python -W error experiments/ucd.py .lake/ucd | diff -u docs/output/unicode.txt -
```

To repeat the [timing experiment](../experiments/benchmark.py), run `python experiments/benchmark.py`. The [recorded times](output/benchmark.txt) compare searches with identical answers on a shared Arrow column. They exclude patch loading and include the full transformation for the explicit fold policy.

## Verify the source inputs

The [manifest](sources.json) pins source files from the pandas 3.1.2 source distribution and the compared upstream tree. The upstream check concerns source, without an assumption that its executable behavior matches the release. Use a fresh directory for these downloads.

```sh
mkdir -p .lake/source
curl -fL https://files.pythonhosted.org/packages/8e/1c/c72c50f6da0283a55096f004c67ecf8f4523eae4dc97fe2b124332ba58f6/pandas-3.1.2.tar.gz -o .lake/source/release.tar.gz
curl -fL https://codeload.github.com/pandas-dev/pandas/tar.gz/e398c4f39b69f77267604d3497d8a5d25175c459 -o .lake/source/upstream.tar.gz
python scripts/source_check.py .lake/source/release.tar.gz --upstream .lake/source/upstream.tar.gz
```

The [source checker](../scripts/source_check.py) hashes the selected archive members without extraction. The [source discussion](prior-work.md) connects the paths to the model.

## Build the manuscript

Install pdfLaTeX with Latin Modern, the AMS packages, booktabs, microtype, geometry, xcolor and hyperref, and install `rsvg-convert` from librsvg. Run `bash docs/paper/build.sh` from the repository root. The [build script](paper/build.sh) uses [main.tex](paper/main.tex) and the SVG to produce `.lake/paper/main.pdf`. Inspect the log for citation and layout warnings. The [distributed PDF](paper/main.pdf) was built locally. Different font and TeX releases may produce different bytes.

The [CI workflow](../.github/workflows/lean.yml) covers the proofs, executable checks and manuscript. The [Palomar configuration](../Palomar/formalization.yaml) and [manual preflight workflow](../.github/workflows/palomar-preflight.yml) specify the local comparison interface.
