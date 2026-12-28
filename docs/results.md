# Results and proof map

The [paper](paper/main.pdf) uses the names at left. The [definitions](../LiteralCase/Defs.lean) model words with lists and letterwise transformations with `flatMap`. The [Challenge](../Palomar/Challenge.lean) repeats the definitions and gives the comparison statements. The [Solution](../Palomar/Solution.lean) applies the corresponding library proofs.

| Manuscript result | Lean declarations | Meaning |
| --- | --- | --- |
| [Observations](../LiteralCase/Equivalence.lean) | `indistinguishable` | Agreement on every pattern is equivalent to equality of the transformed texts. |
| Invariance | `invariance` | Respect for an equivalence given by a spelling is exactly inclusion of the corresponding equality relations. |
| Letter test | `fixed`, `letter_test` | Stable outputs imply idempotence. An idempotent reference spelling reduces the invariance problem to letters. |
| Implication | `implication` | A homomorphism that absorbs another spelling preserves its positive hits. |
| Boundaries | `segment_hit`, `boundaries` | A source segment always gives a transformed match. Under stability and non-erasure the converse holds for every input exactly at unit letter lengths. |
| [Policies](../LiteralCase/Dispatch.lean) | `policies`, `simple_implies_full`, `counterexamples` | Full-fold invariance separates the policies. Simple hits imply full-fold hits on the restricted alphabet. Uppercase can err in either direction against that specification. |
| Enumeration | `enumeration` | The recursive binary language has exact support and no duplicates. Its size is an exact power of two. |
| Kelvin family | `kelvin_words` | Zero flags accept every word. Nonzero flags accept only the repeated ASCII K. |
| Sharp s family | `sharp_words` | Zero flags reject every word. Nonzero flags accept precisely words containing a sharp s. |
| Count | `frequency` | Each family has $2^n-1$ reversals, including the boundary case $n=0$. |

## What connects the math to the software

The [symbol display](../scripts/Alphabet.lean) exports the [mapping table](output/alphabet.txt) from the definitions. The [tests](../experiments/test_literal.py) compare those entries with independently specified letter transformations and compare all short words to the pinned backends. The [Unicode check](../experiments/ucd.py) reads the standard's case tables. It reports [mappings missed outside the alphabet](output/unicode.txt). The finite restriction suffices for the discrepancy theorems.

The model covers literal, case-insensitive, successful string calls. It does not implement native search, regular expressions, missing values or locale and normalization policies. Full-fold invariance is a mathematical specification. The minimal flag correction keeps each backend's unflagged policy and makes no claim to implement full folding. Runtime and compatibility evidence belong to the [release study](prior-work.md) and [verification guide](verification.md).
