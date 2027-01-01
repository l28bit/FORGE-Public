# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Christopher Jones
"""Command-line interface for the FORGE reference application."""

from __future__ import annotations

import argparse
import json
import sys
from typing import Sequence

from forge_ref.config import ConfigError, load_config, resolve_config_path
from forge_ref.health import dumps_health, run_health
from forge_ref.version import get_version


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="forge-ref",
        description="FORGE reference application for Linux packaging qualification.",
    )
    parser.add_argument("--version", action="store_true", help="print version and exit")
    parser.add_argument(
        "--config",
        help="configuration file path (default: /etc/forge-ref/config.ini)",
    )

    sub = parser.add_subparsers(dest="command")
    sub.add_parser("version", help="print the application version")
    sub.add_parser("validate", help="validate configuration")
    sub.add_parser("health", help="run deterministic health checks")
    sub.add_parser("self-test", help="alias for health")
    sub.add_parser("show-config", help="print validated configuration as JSON")
    return parser


def main(argv: Sequence[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(list(argv) if argv is not None else None)

    if args.version or args.command == "version":
        sys.stdout.write(get_version() + "\n")
        return 0

    if args.command is None:
        parser.print_help()
        return 2

    config_path = resolve_config_path(args.config)

    if args.command == "validate":
        try:
            config = load_config(config_path)
        except ConfigError as exc:
            sys.stderr.write(f"INVALID: {exc}\n")
            return 3
        sys.stdout.write(f"VALID: {config.path}\n")
        return 0

    if args.command in {"health", "self-test"}:
        code, payload = run_health(args.config)
        sys.stdout.write(dumps_health(payload))
        return code

    if args.command == "show-config":
        try:
            config = load_config(config_path)
        except ConfigError as exc:
            sys.stderr.write(f"INVALID: {exc}\n")
            return 3
        sys.stdout.write(json.dumps(config.as_dict(), indent=2, sort_keys=True) + "\n")
        return 0

    parser.print_help()
    return 2


if __name__ == "__main__":
    sys.exit(main())
