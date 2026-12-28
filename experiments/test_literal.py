"""Case mappings, search semantics, masks and a source-level dispatch correction."""

from itertools import product
from pathlib import Path
import re
import unittest

import pandas as pd
import pyarrow as pa

from patched import accessor
from reference import folded, whole_segment, with_literal_flags
from reproduce import ALPHABET, FLAG, SIMPLE, literal, word_list


class Literal(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.corrected = accessor()

    def test_single_character_tables(self):
        self.assertEqual([c.translate(SIMPLE) for c in ALPHABET], list("kkkssßßiiı"))
        self.assertEqual([c.upper() for c in ALPHABET], ["K", "K", "K", "S", "S", "SS", "ẞ", "I", "I", "I"])
        self.assertEqual([c.casefold() for c in ALPHABET], ["k", "k", "k", "s", "s", "ss", "ss", "i", "i", "ı"])

        model = Path(__file__).resolve().parents[1] / "docs/output/alphabet.txt"
        actual = [tuple(line.split()) for line in model.read_text().splitlines()]
        expected = [(c, c.upper(), c.translate(SIMPLE), c.casefold()) for c in ALPHABET]
        self.assertEqual(actual, expected)

    def test_restricted_alphabet(self):
        texts = [""] + list(ALPHABET) + word_list(ALPHABET, 2) + word_list(ALPHABET, 3)
        py = pd.Series(texts, dtype="string[python]")
        ar = pd.Series(texts, dtype="string[pyarrow]")
        patterns = [""] + list(ALPHABET) + word_list(ALPHABET, 2)
        for pattern in patterns:
            upper = [pattern.upper() in v.upper() for v in texts]
            simple = [pattern.translate(SIMPLE) in v.translate(SIMPLE) for v in texts]
            full = [pattern.casefold() in v.casefold() for v in texts]
            self.assertEqual(literal(py, pattern).tolist(), upper)
            self.assertEqual(literal(ar, pattern, FLAG).tolist(), upper)
            self.assertEqual(literal(ar, pattern).tolist(), simple)
            self.assertEqual(folded(ar, pattern).tolist(), full)
            self.assertTrue(all(not a or b for a, b in zip(simple, full, strict=True)))
            out = self.corrected(ar).contains(pattern, case=False, regex=False, flags=FLAG)
            self.assertEqual(out.tolist(), simple)

    def test_flags_and_storage(self):
        text = ["K", "ß", "ẞ", "ss", "ı", "i", None, "", "K", ".+", "𐐀"]
        for dtype in (
            "string[python]", "string[pyarrow]", pd.ArrowDtype(pa.string()), object, "str"
        ):
            x = pd.Series(text, dtype=dtype)
            if dtype == "string[pyarrow]" or isinstance(dtype, pd.ArrowDtype):
                self.assertTrue(literal(x, "k")[0])
                self.assertFalse(literal(x, "k", FLAG)[0])
            for pattern, case, flag in product(
                ("k", "SS", "ß", ".+", "𐐨", ""), (True, False), (0, FLAG, re.MULTILINE, re.DOTALL)
            ):
                kwargs = dict(case=case, regex=False, na=False)
                base = x.str.contains(pattern, **kwargs)
                patch = self.corrected(x).contains(pattern, flags=flag, **kwargs)
                pd.testing.assert_series_equal(patch, base)
                ref = with_literal_flags(x, pattern, flags=flag, **kwargs)
                pd.testing.assert_series_equal(ref, base)

    def test_missing(self):
        for storage in ("python", "pyarrow"):
            x = pd.Series(["ß", "SS", None, pd.NA], dtype=f"string[{storage}]")
            self.assertEqual(folded(x, "s").tolist(), [True, True, pd.NA, pd.NA])
            self.assertEqual(folded(x, "s", na=False).tolist(), [True, True, False, False])
            self.assertRaises(TypeError, folded, x, re.compile("s"))

    def test_segment_boundaries(self):
        for x, pat in product(word_list("sß", 3), ("", "s", "ss", "sss", "ß", "sß")):
            if whole_segment(x, pat):
                self.assertIn(pat.casefold(), x.casefold())
        self.assertFalse(whole_segment("ß", "s"))
        self.assertTrue(whole_segment("ß", "SS"))
        self.assertFalse(whole_segment("Å", "A\u030a"))
        self.assertTrue(whole_segment("K", "k"))

    def test_regex_dispatch(self):
        for storage in ("python", "pyarrow"):
            x = pd.Series(["aa", "ß", None], dtype=f"string[{storage}]")
            for flags in (0, FLAG):
                args = dict(case=True, regex=True, flags=flags)
                res = self.corrected(x).contains("^A+", **args)
                pd.testing.assert_series_equal(res, x.str.contains("^A+", **args))
                self.assertEqual(bool(res[0]), bool(flags))

    def test_index_and_real_terms(self):
        index = pd.Index(["Straße", "Kelvin", None], dtype="string[pyarrow]")
        for p in ("STRASSE", "kelvin"):
            observed = literal(index, p)
            fallback = literal(index, p, FLAG)
            self.assertNotEqual(observed[:2].tolist(), fallback[:2].tolist())
            self.assertEqual(self.corrected(index).contains(p, case=False, regex=False, flags=FLAG).tolist(),
                             observed.tolist())


if __name__ == "__main__":
    unittest.main()
