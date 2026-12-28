"""Apply and load the candidate patch on an isolated copy of the release accessor."""

import hashlib
import importlib.util
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory

import pandas.core.strings.accessor as source

ROOT = Path(__file__).resolve().parents[1]


def accessor():
    data = Path(source.__file__).read_bytes()
    path = "pandas/core/strings/accessor.py"
    inputs = json.loads((ROOT / "docs/sources.json").read_text())
    if hashlib.sha256(data).hexdigest() != inputs["release"]["files"][path]:
        raise ValueError("expected the pinned release accessor")
    with TemporaryDirectory() as work:
        tmp = Path(work) / path
        tmp.parent.mkdir(parents=True)
        tmp.write_bytes(data)
        subprocess.run(
            ["git", "apply", str(ROOT / "patches/literal-flags.diff")],
            cwd=work, check=True,
        )
        spec = importlib.util.spec_from_file_location("pandas.core.strings.accessor", tmp)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        return module.StringMethods
