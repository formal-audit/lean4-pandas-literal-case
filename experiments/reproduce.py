"""Trace case-insensitive literal dispatch in the pinned release."""

from itertools import product
import re
import unicodedata

import pandas as pd
import pyarrow as pa
import pyarrow.compute as pc

from reference import folded, whole_segment, with_literal_flags

FLAG = re.IGNORECASE
ALPHABET = "KkKSsßẞIiı"
SIMPLE = str.maketrans("KKSẞI", "kksßi")


def literal(column, pattern, flags=0):
    return column.str.contains(pattern, case=False, regex=False, flags=flags)


def word_list(alphabet, n):
    return ["".join(word) for word in product(alphabet, repeat=n)]


def example():
    print("text pattern Python Arrow Arrow+flag full segment")
    for text, pat in (
        ("K", "k"), ("ß", "SS"), ("ẞ", "ß"), ("ı", "i"), ("ß", "s"),
        ("Straße", "STRASSE"), ("Kelvin", "kelvin"), ("fluff", "ﬂu")
    ):
        py = pd.Series([text], dtype="string[python]")
        ar = pd.Series([text], dtype="string[pyarrow]")
        row = [
            literal(py, pat)[0], literal(ar, pat)[0], literal(ar, pat, FLAG)[0],
            folded(ar, pat)[0], whole_segment(text, pat),
        ]
        assert row[0] == row[2] == (pat.upper() in text.upper())
        assert row[1] == pc.match_substring(pa.array([text]), pat, ignore_case=True)[0].as_py()
        assert row[3] == (pat.casefold() in text.casefold())
        fixed = with_literal_flags(ar, pat, case=False, regex=False, flags=FLAG)
        assert fixed[0] == row[1]
        print(text, pat, *[int(value) for value in row])
    print("upper on ß", *(pd.Series(["ß"], dtype="string[" + s + "]").str.upper()[0]
                            for s in ("python", "pyarrow")))


def census():
    differences = expansions = 0
    for start in range(0, 0x110000, 8192):
        values = [chr(n) for n in range(start, start + 8192) if not 0xD800 <= n < 0xE000]
        py = pd.Series(values, dtype="string[python]")
        ar = pd.Series(values, dtype="string[pyarrow]")
        expected = [c.upper() for c in values]
        observed = ar.str.upper().tolist()
        assert py.str.upper().tolist() == expected
        assert observed == pc.utf8_upper(pa.array(values)).to_pylist()
        assert py.str.casefold().tolist() == ar.str.casefold().tolist() == [c.casefold() for c in values]
        for a, b in zip(expected, observed, strict=True):
            if a != b:
                differences += 1
                expansions += len(a) > 1
    assert (differences, expansions) == (150, 102)
    print("scalar upper differences", differences, "with Python expansion", expansions)
    print("scalar casefold differences", 0)


def families():
    print("n words Kelvin losses sharp-s gains")
    for n in range(13):
        text = pd.Series(word_list("KK", n), dtype="string[pyarrow]")
        pat = "k" * n
        direct = literal(text, pat)
        flagged = literal(text, pat, FLAG)
        assert direct.all() and flagged.tolist() == [x == "K"*n for x in text]
        assert direct.equals(with_literal_flags(text, pat, case=False, flags=FLAG, regex=False))
        losses = int((direct & ~flagged).sum())
        text = pd.Series(word_list("sß", n), dtype="string[pyarrow]")
        pat = "s" * (n + 1)
        direct = literal(text, pat)
        flagged = literal(text, pat, FLAG)
        assert not direct.any() and flagged.tolist() == ["ß" in x for x in text]
        assert direct.equals(with_literal_flags(text, pat, case=False, flags=FLAG, regex=False))
        gains = int((flagged & ~direct).sum())
        assert losses == gains == 2**n-1
        if n in (0, 1, 2, 4, 8, 12):
            print(n, 2**n, losses, gains)


def main():
    assert pd.__git_version__ == "c00460c6f8607524c07f0b506fb232256e1dded2"
    assert (pd.__version__, pa.__version__, unicodedata.unidata_version) == ("3.1.2", "27.0.0", "16.0.0")
    print("pandas", pd.__version__, "PyArrow", pa.__version__, "Python UCD", unicodedata.unidata_version)
    example()
    census()
    families()


if __name__ == "__main__":
    main()
