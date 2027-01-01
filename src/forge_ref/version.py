# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Christopher Jones
"""Version discovery for installed and source-tree execution."""

from __future__ import annotations

import os
from pathlib import Path

_FALLBACK_VERSION = "0.0.0"


def _candidate_version_files() -> list[Path]:
    here = Path(__file__).resolve()
    candidates = [
        Path("/usr/share/forge-ref/VERSION"),
        Path("/usr/share/forge-ref/lib/VERSION"),
        Path("/usr/lib/forge-ref/VERSION"),
        here.parent / "VERSION",
        here.parents[2] / "VERSION",
    ]
    env_root = os.environ.get("FORGE_REF_ROOT")
    if env_root:
        candidates.insert(0, Path(env_root) / "VERSION")
    return candidates


def get_version() -> str:
    for path in _candidate_version_files():
        try:
            text = path.read_text(encoding="utf-8").strip()
        except OSError:
            continue
        if text:
            return text.splitlines()[0].strip()
    return _FALLBACK_VERSION
