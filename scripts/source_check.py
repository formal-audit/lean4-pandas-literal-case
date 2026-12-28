"""Verify the source files used for the release and upstream comparisons."""

import argparse
import hashlib
import json
import tarfile
from pathlib import Path

MANIFEST = Path(__file__).resolve().parents[1] / "docs/sources.json"


def check(archive, entry):
    with tarfile.open(archive, "r:gz") as tar:
        for suffix, digest in entry["files"].items():
            name = entry["prefix"] + "/" + suffix
            info = tar.getmember(name)
            if not info.isfile():
                raise ValueError(f"Missing regular source file {name}")
            with tar.extractfile(info) as source:
                actual = hashlib.file_digest(source, "sha256").hexdigest()
            if digest != actual:
                raise ValueError(f"Unexpected content at {name}")
    print(entry["revision"], "source hashes verified")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("release", type=Path)
    parser.add_argument("--upstream", type=Path)
    args = parser.parse_args()
    manifest = json.loads(MANIFEST.read_text())
    check(args.release, manifest["release"])
    if args.upstream:
        check(args.upstream, manifest["upstream"])


if __name__ == "__main__":
    main()
