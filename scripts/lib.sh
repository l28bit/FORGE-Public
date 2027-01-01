#!/usr/bin/env bash
# Shared helpers for FORGE packaging scripts.

set -euo pipefail

forge_root() {
  local here
  here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
  printf '%s\n' "$here"
}

forge_version() {
  tr -d '[:space:]' < "$(forge_root)/VERSION"
}

forge_gnupghome() {
  printf '%s\n' "${FORGE_GNUPGHOME:-/var/tmp/forge-qualification-gnupg}"
}

log() {
  printf '[forge] %s\n' "$*" >&2
}

die() {
  printf '[forge] ERROR: %s\n' "$*" >&2
  exit 1
}

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

json_escape() {
  python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))' <<<"$1"
}
