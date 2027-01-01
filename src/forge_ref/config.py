# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Christopher Jones
"""Configuration loading and validation for forge-ref."""

from __future__ import annotations

import configparser
import os
from dataclasses import dataclass
from pathlib import Path

DEFAULT_CONFIG_PATH = Path("/etc/forge-ref/config.ini")
REQUIRED_SECTION = "forge"
REQUIRED_KEYS = ("environment", "health_token", "log_level")
ALLOWED_ENVIRONMENTS = frozenset({"qualification", "lab", "production"})
ALLOWED_LOG_LEVELS = frozenset({"debug", "info", "warning", "error"})
EXPECTED_HEALTH_TOKEN = "forge-ref-ok"


class ConfigError(ValueError):
    """Raised when configuration is missing or invalid."""


@dataclass(frozen=True)
class ForgeConfig:
    path: Path
    environment: str
    health_token: str
    log_level: str

    def as_dict(self) -> dict[str, str]:
        return {
            "path": str(self.path),
            "environment": self.environment,
            "health_token": self.health_token,
            "log_level": self.log_level,
        }


def resolve_config_path(explicit: str | None = None) -> Path:
    if explicit:
        return Path(explicit)
    env_path = os.environ.get("FORGE_REF_CONFIG")
    if env_path:
        return Path(env_path)
    return DEFAULT_CONFIG_PATH


def load_config(path: Path) -> ForgeConfig:
    if not path.is_file():
        raise ConfigError(f"configuration file not found: {path}")

    parser = configparser.ConfigParser(interpolation=None)
    try:
        read_ok = parser.read(path, encoding="utf-8")
    except configparser.Error as exc:
        raise ConfigError(f"configuration parse failed: {exc}") from exc

    if not read_ok:
        raise ConfigError(f"configuration file could not be read: {path}")
    if REQUIRED_SECTION not in parser:
        raise ConfigError(f"missing required section [{REQUIRED_SECTION}]")

    section = parser[REQUIRED_SECTION]
    try:
        missing = [key for key in REQUIRED_KEYS if key not in section or not section[key].strip()]
        environment = section["environment"].strip() if "environment" in section else ""
        health_token = section["health_token"].strip() if "health_token" in section else ""
        log_level = section["log_level"].strip().lower() if "log_level" in section else ""
    except configparser.Error as exc:
        raise ConfigError(f"configuration parse failed: {exc}") from exc
    if missing:
        raise ConfigError("missing required keys: " + ", ".join(missing))

    if environment not in ALLOWED_ENVIRONMENTS:
        raise ConfigError(
            "environment must be one of: " + ", ".join(sorted(ALLOWED_ENVIRONMENTS))
        )
    if log_level not in ALLOWED_LOG_LEVELS:
        raise ConfigError(
            "log_level must be one of: " + ", ".join(sorted(ALLOWED_LOG_LEVELS))
        )
    if health_token != EXPECTED_HEALTH_TOKEN:
        raise ConfigError("health_token does not match the expected qualification token")

    return ForgeConfig(
        path=path,
        environment=environment,
        health_token=health_token,
        log_level=log_level,
    )
