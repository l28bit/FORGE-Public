#!/usr/bin/env bash
# Cross-distribution package lifecycle tests in disposable containers.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
RESULT_DIR="${ROOT}/qualification/results"
mkdir -p "${RESULT_DIR}"
ENGINE="${FORGE_CONTAINER_ENGINE:-podman}"
need_cmd "${ENGINE}"

run_one() {
  local name="$1" image="$2" family="$3"
  local log="${ROOT}/qualification/logs/container-${name}.log"
  mkdir -p "${ROOT}/qualification/logs"
  log "container ${name} (${image})"
  if "${ENGINE}" run --rm \
      -v "${ROOT}:/work:Z" \
      -w /work \
      "${image}" \
      bash -lc "set -euo pipefail; ${family}" >"${log}" 2>&1; then
    printf '{"suite":"container-matrix","name":"%s","status":"PASSED","detail":"%s"}\n' "${name}" "${image}" >> "${RESULT_DIR}/container-matrix.jsonl"
  else
    printf '{"suite":"container-matrix","name":"%s","status":"FAILED","detail":"%s"}\n' "${name}" "${image}" >> "${RESULT_DIR}/container-matrix.jsonl"
    cat "${log}" >&2 || true
    return 1
  fi
}

: > "${RESULT_DIR}/container-matrix.jsonl"

DEB_PREP='export DEBIAN_FRONTEND=noninteractive; apt-get update -y >/dev/null; apt-get install -y python3 make >/dev/null;'
RPM_PREP_DNF='dnf -y install python3 rpm >/dev/null;'

run_one ubuntu-24.04 docker.io/library/ubuntu:24.04 \
  "${DEB_PREP} dpkg -i dist/deb/forge-ref_1.0.0-1_all.deb; forge-ref version | grep -qx 1.0.0; forge-ref validate; forge-ref health >/dev/null; dpkg -i dist/deb/forge-ref_1.1.0-1_all.deb; forge-ref version | grep -qx 1.1.0; dpkg --purge forge-ref; hash -r; test ! -e /usr/bin/forge-ref"

run_one debian-12 docker.io/library/debian:12 \
  "${DEB_PREP} dpkg -i dist/deb/forge-ref_1.0.0-1_all.deb; forge-ref version | grep -qx 1.0.0; forge-ref validate; forge-ref health >/dev/null; dpkg -i dist/deb/forge-ref_1.1.0-1_all.deb; forge-ref version | grep -qx 1.1.0; dpkg --purge forge-ref; hash -r; test ! -e /usr/bin/forge-ref"

run_one fedora-43 docker.io/library/fedora:43 \
  "${RPM_PREP_DNF} rpm -Uvh dist/rpm/forge-ref-1.0.0-1.noarch.rpm; forge-ref version | grep -qx 1.0.0; forge-ref validate; forge-ref health >/dev/null; rpm -Uvh dist/rpm/forge-ref-1.1.0-1.noarch.rpm; forge-ref version | grep -qx 1.1.0; rpm -e forge-ref; hash -r; test ! -e /usr/bin/forge-ref"

run_one rocky-9 docker.io/library/rockylinux:9 \
  "dnf -y install python3 rpm >/dev/null; rpm -Uvh dist/rpm/forge-ref-1.0.0-1.noarch.rpm; forge-ref version | grep -qx 1.0.0; forge-ref validate; forge-ref health >/dev/null; rpm -Uvh dist/rpm/forge-ref-1.1.0-1.noarch.rpm; forge-ref version | grep -qx 1.1.0; rpm -e forge-ref; hash -r; test ! -e /usr/bin/forge-ref"

log "container matrix complete"
cat "${RESULT_DIR}/container-matrix.jsonl"
