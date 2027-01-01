# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Christopher Jones
"""Deterministic health and self-test checks."""

from __future__ import annotations

import hashlib
import json
import os
import shutil
import sys
from pathlib import Path

from forge_ref.config import ConfigError, ForgeConfig, load_config, resolve_config_path
from forge_ref.version import get_version

HEALTH_SCHEMA = 1


def _sha256_file(path: Path) -> str | None:
    if not path.is_file():
        return None
    digest = hashlib.sha256()
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(65536), b""):
            digest.update(chunk)
    return digest.hexdigest()


def run_health(config_path: str | None = None) -> tuple[int, dict[str, object]]:
    version = get_version()
    path = resolve_config_path(config_path)
    checks: list[dict[str, object]] = []

    checks.append(
        {
            "name": "version_present",
            "ok": version != "0.0.0",
            "detail": version,
        }
    )

    config: ForgeConfig | None = None
    try:
        config = load_config(path)
        checks.append({"name": "config_valid", "ok": True, "detail": str(path)})
    except ConfigError as exc:
        checks.append({"name": "config_valid", "ok": False, "detail": str(exc)})

    binary_candidates = [
        Path("/usr/bin/forge-ref"),
        Path(__file__).resolve().parents[1] / "bin" / "forge-ref",
    ]
    argv0 = Path(sys.argv[0]).resolve() if sys.argv and sys.argv[0] else None
    if argv0 is not None:
        binary_candidates.append(argv0)
    which = shutil.which("forge-ref")
    if which:
        binary_candidates.append(Path(which))
    env_root = os.environ.get("FORGE_REF_ROOT")
    if env_root:
        root = Path(env_root)
        binary_candidates.extend(
            [
                root / "bin" / "forge-ref",
                root.parent.parent / "bin" / "forge-ref",
            ]
        )
    binary = next(
        (
            candidate
            for candidate in binary_candidates
            if candidate.is_file() and "forge-ref" in candidate.name
        ),
        None,
    )
    checks.append(
        {
            "name": "cli_present",
            "ok": binary is not None or os.environ.get("FORGE_REF_ALLOW_SOURCE") == "1",
            "detail": str(binary) if binary else "source-tree execution",
        }
    )

    payload = {
        "schema": HEALTH_SCHEMA,
        "application": "forge-ref",
        "version": version,
        "status": "healthy" if all(bool(item["ok"]) for item in checks) else "unhealthy",
        "config_sha256": _sha256_file(path),
        "environment": config.environment if config else None,
        "checks": checks,
    }
    return (0 if payload["status"] == "healthy" else 4), payload


def dumps_health(payload: dict[str, object]) -> str:
    return json.dumps(payload, indent=2, sort_keys=True) + "\n"
