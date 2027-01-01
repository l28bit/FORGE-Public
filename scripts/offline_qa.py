#!/usr/bin/python3
"""Deterministic offline packaging QA analyzer.

AI or external model output is optional and never substitutes for executable tests.
This baseline classifies failures from logs without network access.
"""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

RULES = [
    ("missing-dependency", re.compile(r"nothing provides|unmet dependencies|Depends:.*but it is not|No match for argument", re.I)),
    ("signature-failure", re.compile(r"BAD signature|gpg:.*BAD|NO_PUBKEY|not signed|signature.*fail", re.I)),
    ("corrupt-package", re.compile(r"invalid magic|unexpected end of file|checksum.*fail|damaged", re.I)),
    ("permission-error", re.compile(r"Permission denied|Operation not permitted", re.I)),
    ("build-failure", re.compile(r"rpmbuild:|dpkg-buildpackage: error|make: \*\*\*", re.I)),
    ("config-error", re.compile(r"INVALID:|configuration file not found|missing required", re.I)),
]


def classify(text: str) -> list[str]:
    hits = [name for name, pattern in RULES if pattern.search(text)]
    return hits or ["unclassified"]


def analyze_paths(paths: list[Path]) -> dict[str, object]:
    findings = []
    for path in paths:
        text = path.read_text(encoding="utf-8", errors="replace")
        findings.append(
            {
                "path": str(path),
                "classes": classify(text),
                "bytes": len(text.encode("utf-8")),
            }
        )
    return {
        "engine": "offline-deterministic",
        "ai_used": False,
        "findings": findings,
        "note": "Executable tests remain authoritative. This report only classifies logs.",
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("logs", nargs="+")
    parser.add_argument("--output", required=True)
    args = parser.parse_args()
    report = analyze_paths([Path(item) for item in args.logs])
    Path(args.output).write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
