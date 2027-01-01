#!/usr/bin/python3
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Christopher Jones
"""Dependency-free unit test runner used when pytest is unavailable."""

from __future__ import annotations

import json
import sys
import tempfile
import traceback
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "src"
sys.path.insert(0, str(SRC))

from forge_ref.cli import main  # noqa: E402
from forge_ref.config import ConfigError, load_config  # noqa: E402
from forge_ref.health import run_health  # noqa: E402
from forge_ref.version import get_version  # noqa: E402

CONFIG = ROOT / "config" / "config.ini"


class Failure(Exception):
    pass


def expect(condition: bool, message: str) -> None:
    if not condition:
        raise Failure(message)


def test_version_matches_version_file() -> None:
    expected = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
    expect(get_version() == expected, f"version {get_version()} != {expected}")


def test_cli_version() -> None:
    expect(main(["version"]) == 0, "version command failed")


def test_validate_ok() -> None:
    expect(main(["--config", str(CONFIG), "validate"]) == 0, "validate failed")


def test_health_is_deterministic() -> None:
    code1, payload1 = run_health(str(CONFIG))
    code2, payload2 = run_health(str(CONFIG))
    expect(code1 == 0, "health returned non-zero")
    expect(payload1 == payload2, "health output is not deterministic")
    expect(payload1["status"] == "healthy", "health status is not healthy")
    json.dumps(payload1)


def test_invalid_config() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        bad = Path(tmp) / "bad.ini"
        bad.write_text("[forge]\nenvironment = qualification\n", encoding="utf-8")
        try:
            load_config(bad)
            raise Failure("invalid config was accepted")
        except ConfigError:
            pass
        expect(main(["--config", str(bad), "validate"]) == 3, "validate did not reject bad config")


def test_malformed_interpolation_is_config_error() -> None:
    with tempfile.TemporaryDirectory() as tmp:
        bad = Path(tmp) / "interp.ini"
        bad.write_text(
            "[forge]\nenvironment = qualification\nhealth_token = %\nlog_level = info\n",
            encoding="utf-8",
        )
        try:
            load_config(bad)
            raise Failure("malformed interpolation was accepted")
        except ConfigError:
            pass
        expect(main(["--config", str(bad), "validate"]) == 3, "validate did not reject malformed interpolation")
        code, payload = run_health(str(bad))
        expect(code == 4, "health did not reject malformed interpolation")
        expect(payload["status"] == "unhealthy", "health status was not unhealthy")


def test_missing_command_is_usage_error() -> None:
    expect(main([]) == 2, "missing command did not return usage error")


TESTS = [
    test_version_matches_version_file,
    test_cli_version,
    test_validate_ok,
    test_health_is_deterministic,
    test_invalid_config,
    test_malformed_interpolation_is_config_error,
    test_missing_command_is_usage_error,
]


def main_runner() -> int:
    import os

    os.environ["FORGE_REF_ALLOW_SOURCE"] = "1"
    os.environ["FORGE_REF_CONFIG"] = str(CONFIG)
    os.environ["FORGE_REF_ROOT"] = str(ROOT)

    failed = 0
    for test in TESTS:
        try:
            test()
            print(f"PASS {test.__name__}")
        except Exception as exc:  # noqa: BLE001 - test runner must report any failure
            failed += 1
            print(f"FAIL {test.__name__}: {exc}")
            traceback.print_exc()
    print(f"{len(TESTS) - failed} passed, {failed} failed, {len(TESTS)} total")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main_runner())
