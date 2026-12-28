# A redundant flag can reverse a literal search in pandas

Filtering the same column for the same literal can both gain and lose matches when a caller repeats the request to ignore case. The effect occurs with `regex=False`. It depends on the search algorithm selected by pandas.

[Paper](docs/paper/main.pdf) · [LaTeX](docs/paper/main.tex) · [Proof map](docs/results.md) · [Source and prior work](docs/prior-work.md) · [Verification](docs/verification.md)

## Prior work

[Issue 52037](https://github.com/pandas-dev/pandas/issues/52037) and [Arrow issue 34599](https://github.com/apache/arrow/issues/34599) identify uppercase differences. [PR 72046](https://github.com/pandas-dev/pandas/pull/72046) documents storage differences, and [PR 66707](https://github.com/pandas-dev/pandas/pull/66707) corrects a regex rewrite that reached literal search. The redundant-flag effect here follows a separate dispatch condition. The proofs characterize invariance and source boundaries and count reversals on explicit input families. The [Unicode standard](https://www.unicode.org/versions/Unicode16.0.0/core-spec/chapter-3/) provides the equivalence used to compare policies.

## Try it

```python
import pandas as pd
import re

for value, pattern in [("\u212a", "k"), ("ß", "SS")]:
    x = pd.Series([value], dtype="string[pyarrow]")
    print([bool(x.str.contains(pattern, case=False, regex=False, flags=f)[0])
           for f in (0, re.IGNORECASE)])
```

On [pandas 3.1.2 and PyArrow 27.0.0](docs/output/reproduction.txt) the Kelvin sign prints `[True, False]` and sharp s prints `[False, True]`. The same effect reaches `Index.str.contains`. A filter for `"STRASSE"` can omit `"Straße"`.

![The same flag reverses decisions in opposite directions for Kelvin sign and sharp s.](docs/figures/example.svg)

## How a literal takes the regex fallback

The [accessor](https://github.com/pandas-dev/pandas/blob/c00460c6f8607524c07f0b506fb232256e1dded2/pandas/core/strings/accessor.py#L1540-L1552) forwards the flag to the [Arrow string backend](https://github.com/pandas-dev/pandas/blob/c00460c6f8607524c07f0b506fb232256e1dded2/pandas/core/arrays/string_arrow.py#L442-L463). A nonzero flag selects [Python matching](https://github.com/pandas-dev/pandas/blob/c00460c6f8607524c07f0b506fb232256e1dded2/pandas/core/strings/object_array.py#L141-L164). The literal branch there uses uppercase strings and ignores the flag itself. Without a flag, [Arrow](https://github.com/apache/arrow/blob/90e35ebf8f39f2919a806b393216ba4dc8e1ca5d/cpp/src/arrow/compute/kernels/scalar_string_ascii.cc#L1382-L1395) performs a literal search with simple case folding.

The [known uppercase difference](https://github.com/pandas-dev/pandas/issues/52037) illustrates why choosing Unicode semantics matters. It does not explain the literal search by itself. Arrow's uppercase of `ß` is `ẞ`. The search uses a separate kernel.

## What the proofs establish

* [Equivalence](LiteralCase/Equivalence.lean) gives a character test for invariance of a search under any idempotent letterwise mapping. A separate theorem characterizes when searching transformed text agrees with matching a complete source segment. For example, a search for `s` in the full fold of `ß` can split the expansion `ss`.
* [Dispatch](LiteralCase/Dispatch.lean) specializes the results to an explicit [alphabet](docs/output/alphabet.txt). On length-$n$ words from `K` and `K`, the pattern `k` repeated $n$ times loses all but one match under the flag. On words from `s` and `ß`, the pattern `s` repeated $n+1$ times gains a match on all but one word. In either family the affected fraction is $1-2^{-n}$. The constructed languages give no prevalence estimate for production text.

Lean checks the word models. [Release tests](experiments/test_literal.py) compare actual substring results with those models and exercise a source patch. A [Unicode data check](experiments/ucd.py) verifies the character tables independently and identifies [version differences](docs/output/unicode.txt) beyond the formal alphabet.

## Choosing a policy

The [candidate patch](patches/literal-flags.diff) clears regex flags for literals. It preserves the existing unflagged behavior of each backend. This changes results for callers relying on the flag to force Python fallback. The [reference implementation](experiments/reference.py) also supports a common full-fold policy across backends.

```python
x.str.casefold().str.contains(pattern.casefold(), regex=False)
```

Use this for a literal substring of the folded text. It allows matches inside expansions and does not normalize canonical equivalents or apply locale-specific rules.

```sh
lake build
lake env lean scripts/Audit.lean
lake env lake comparator --config=Palomar/comparator.json
python3.14 -m venv .venv
. .venv/bin/activate
python -m pip install -r requirements.txt
bash scripts/check.sh
bash docs/paper/build.sh
```

[Challenge](Palomar/Challenge.lean) · [Solution](Palomar/Solution.lean) · [Comparator](Palomar/comparator.json) · [Metadata](Palomar/formalization.yaml) · [Credits](docs/CREDITS.md) · [Apache-2.0](LICENSE)
