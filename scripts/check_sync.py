"""Check statement identity, coverage, source links and publication files."""

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
NS = "LiteralCase"
P = ROOT / "Palomar"
DOC = ROOT / "docs"


def require(test, error):
    if not test:
        raise ValueError(error)


def interface():
    config = json.loads((P / "comparator.json").read_text())
    names = config["theorem_names"]
    require(len(set(names)) == len(names) and names, "Invalid theorem list")
    require(config.get("enable_nanoda"), "Independent kernel disabled")
    require(
        set(config["permitted_axioms"]) == {"propext", "Classical.choice", "Quot.sound"},
        "Unexpected permitted axioms",
    )
    defs = (ROOT / NS / "Defs.lean").read_text().split("@[expose]", 1)[1].strip()
    blocks = []
    for module in ("Challenge", "Solution"):
        require(config[module.lower() + "_module"] == "Palomar." + module, module)
        body = (P / (module + ".lean")).read_text()
        if module == "Challenge":
            require(len(body.splitlines()) <= 1000 and len(body.encode()) <= 102400, "Size")
            require(body.split("@[expose]", 1)[1].split("\nopen " + NS + "\n", 1)[0].strip() == defs, "Definitions differ")
        body = body.split("namespace " + NS + "Challenge\n", 1)[1]
        signatures = re.findall(r"^theorem (\w+)(.*?)(?= := (?:by|@))", body, re.M | re.S)
        require([NS + "Challenge." + key for key, _ in signatures] == names, module)
        blocks.append(signatures)
    require(blocks[0] == blocks[1], "Statement mismatch")
    meta = (P / "formalization.yaml").read_text()
    mapping = re.findall(
        r'^    - source: "([^"]+)"\n      lean: (\S+)\n      module: Palomar.Solution\n      status: proved$',
        meta, re.M,
    )
    require([nm for _, nm in mapping] == names, "Alignment mismatch")
    modules = {NS, "Palomar.Solution"} | {NS + "." + p.stem for p in (ROOT / NS).glob("*.lean")}
    audit = (ROOT / "scripts/Audit.lean").read_text()
    require(set(re.findall(r"^import all (.+)$", audit, re.M)) == modules, "Audit coverage")
    for path in [ROOT / (nm.replace(".", "/") + ".lean") for nm in modules] + [ROOT / "scripts/Audit.lean"]:
        src = path.read_text()
        require(src.startswith("module\n"), str(path))
        for bad in [r"\bsorry\b", r"\badmit\b", r"\baxiom\b", r"\bnative_decide\b", r"\bimplemented_by\b"]:
            require(not re.search(bad, src), f"Unexpected {bad} in {path}")
    return mapping


def documents(mapping):
    tex = (DOC / "paper/main.tex").read_text()
    results = (DOC / "results.md").read_text()
    labels = re.findall(r"\\label\{(thm:[^}]+)\}", tex)
    require(len(labels) == len(set(labels)), "Repeated theorem label")
    require(set(labels) == {key for key, _ in mapping}, "Theorem coverage")
    require(len(labels) == tex.count(r"\begin{proof}"), "Proof coverage")
    for _, name in mapping:
        require("`" + name.rsplit(".", 1)[1] + "`" in results, "Missing " + name)
    for file in [ROOT / "README.md", *DOC.rglob("*.md")]:
        for link in re.findall(r"\]\(([^)]+)\)", file.read_text()):
            path = link.split("#", 1)[0]
            if path and "://" not in path:
                require((file.parent / path).exists(), f"Broken link in {file}: {link}")
    require((DOC / "paper/main.pdf").read_bytes().startswith(b"%PDF-"), "PDF missing")


if __name__ == "__main__":
    documents(interface())
    print("Statements, audit coverage, theorem map and document links agree.")
