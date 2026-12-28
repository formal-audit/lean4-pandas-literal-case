"""Check character tables independently with the Unicode Character Database."""

from collections import Counter
from hashlib import sha256
from pathlib import Path
import sys

import pyarrow as pa
import pyarrow.compute as pc

from reproduce import ALPHABET, SIMPLE

FILES = {
    "CaseFolding.txt": "6f1f9c588eb4a5c718d9e8f93b782685e5c7fec872cf05e8e6878053599e09bb",
    "CaseFolding15.txt": "4e55acfdc32825a22e87670e9056a3bf94ad7c5400065778e9e10f8314372bcf",
    "SpecialCasing.txt": "8d5de354eef79f2395a54c9c7dcebbaf3d30fc962d0f85611ea97aa973a0c451",
    "UnicodeData.txt": "ff58e5823bd095166564a006e47d111130813dcf8bf234ef79fa51a870edb48f",
}


def rows(root, name):
    data = (root / name).read_bytes()
    if sha256(data).hexdigest() != FILES[name]:
        raise ValueError(name)
    for line in data.decode("utf8").splitlines():
        fields = line.partition("#")[0].strip()
        if fields:
            yield [item.strip() for item in fields.split(";")]


def decode(seq):
    return "".join(chr(int(x, 16)) for x in seq.split())


def folds(root, name, statuses):
    return {decode(k): decode(v) for k, status, v, *_ in rows(root, name) if status in statuses}


def main(root):
    simple = folds(root, "CaseFolding.txt", {"C", "S"})
    baseline = folds(root, "CaseFolding15.txt", {"C", "S"})
    full = folds(root, "CaseFolding.txt", {"C", "F"})
    upper = {decode(row[0]): decode(row[12]) for row in rows(root, "UnicodeData.txt") if row[12]}
    specials = {decode(row[0]): decode(row[3]) for row in rows(root, "SpecialCasing.txt") if not row[4]}
    upper.update(specials)
    for code in range(0x110000):
        if 0xD800 <= code < 0xE000:
            continue
        c = chr(code)
        assert full.get(c, c) == c.casefold()
        assert upper.get(c, c) == c.upper()
    assert all(c.translate(SIMPLE) == simple.get(c, c) for c in ALPHABET)
    assert all(a.casefold() == b.casefold() for a, b in simple.items())
    print("Python upper and casefold match UCD 16.0 on every Unicode scalar")
    missed = set()
    for a, b in simple.items():
        ab = pc.match_substring(pa.array([a]), b, ignore_case=True)[0].as_py()
        ba = pc.match_substring(pa.array([b]), a, ignore_case=True)[0].as_py()
        assert ab == ba
        if not ab:
            missed.add((a, b))
    assert set(baseline.items()) <= set(simple.items())
    assert missed == set(simple.items()) - set(baseline.items())
    print("UCD 16.0 simple pairs", len(simple), "Arrow misses", len(missed))
    print("UCD 15.1 simple pairs", len(baseline), "Arrow misses", 0)
    splits = [f"U+{ord(a):04X}" for a, b in simple.items() if a.upper() != b.upper()]
    print("simple pairs with distinct upper", *splits)
    print("full-fold image lengths", sorted(Counter(map(len, full.values())).items()))


if __name__ == "__main__":
    main(Path(sys.argv[1]))
