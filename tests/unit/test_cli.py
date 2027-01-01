# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Christopher Jones
"""Unit tests for the FORGE reference application."""

from __future__ import annotations

import json
import os
from pathlib import Path

import pytest

from forge_ref.cli import main
from forge_ref.config import ConfigError, load_config
from forge_ref.health import run_health
from forge_ref.version import get_version

ROOT = Path(__file__).resolve().parents[2]
CONFIG = ROOT / "config" / "config.ini"


@pytest.fixture(autouse=True)
def _source_mode(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("FORGE_REF_ALLOW_SOURCE", "1")
    monkeypatch.setenv("FORGE_REF_CONFIG", str(CONFIG))
    monkeypatch.setenv("FORGE_REF_ROOT", str(ROOT))


def test_version_matches_version_file() -> None:
    expected = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
    assert get_version() == expected


def test_cli_version(capsys: pytest.CaptureFixture[str]) -> None:
    assert main(["version"]) == 0
    assert capsys.readouterr().out.strip() == get_version()


def test_validate_ok(capsys: pytest.CaptureFixture[str]) -> None:
    assert main(["validate"]) == 0
    assert "VALID:" in capsys.readouterr().out


def test_health_is_deterministic() -> None:
    code1, payload1 = run_health(str(CONFIG))
    code2, payload2 = run_health(str(CONFIG))
    assert code1 == 0
    assert payload1 == payload2
    assert payload1["status"] == "healthy"
    json.dumps(payload1)


def test_invalid_config(tmp_path: Path) -> None:
    bad = tmp_path / "bad.ini"
    bad.write_text("[forge]\nenvironment = qualification\n", encoding="utf-8")
    with pytest.raises(ConfigError):
        load_config(bad)
    assert main(["--config", str(bad), "validate"]) == 3


def test_malformed_interpolation_is_config_error(tmp_path: Path) -> None:
    bad = tmp_path / "interp.ini"
    bad.write_text(
        "[forge]\nenvironment = qualification\nhealth_token = %\nlog_level = info\n",
        encoding="utf-8",
    )
    with pytest.raises(ConfigError):
        load_config(bad)
    assert main(["--config", str(bad), "validate"]) == 3
    code, payload = run_health(str(bad))
    assert code == 4
    assert payload["status"] == "unhealthy"


def test_missing_command_is_usage_error() -> None:
    assert main([]) == 2
