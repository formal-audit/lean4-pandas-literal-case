"""Dispatch timings on a shared column. The flag patch uses the copied accessor."""

from statistics import median
from timeit import repeat

import pandas as pd

from patched import accessor
from reference import folded
from reproduce import FLAG, literal

text = pd.Series(["Ordinary label", "KELVIN", "Straße", "No match", None]*20_000,
                 dtype="string[pyarrow]")
corrected = accessor()(text)
pattern = "kelvin"
routines = {
    "direct": lambda: literal(text, pattern),
    "with flag": lambda: literal(text, pattern, FLAG),
    "patched with flag": lambda: corrected.contains(pattern, case=False, regex=False, flags=FLAG),
    "full fold": lambda: folded(text, pattern),
}
print("Arrow, rows", len(text), "median of 9 runs in milliseconds")
for name, fn in routines.items():
    pd.testing.assert_series_equal(fn(), routines["direct"]())
    print(name, format(1000 * median(repeat(fn, number=1, repeat=9)), ".2f"))
