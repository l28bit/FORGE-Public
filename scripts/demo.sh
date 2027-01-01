#!/usr/bin/env bash
# Repeatable demonstration of package build, install, repository verification,
# upgrade, configuration preservation, and rollback.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
need_cmd python3

echo "== unit tests =="
make -C "${ROOT}" check

if command -v rpmbuild >/dev/null 2>&1; then
  echo "== RPM build =="
  "${SCRIPT_DIR}/build-rpm.sh" 1.0.0 1.1.0
  "${SCRIPT_DIR}/generate-test-keys.sh"
  FORGE_SIGN_REPO=1 "${SCRIPT_DIR}/build-rpm-repo.sh"
  if [[ "$(id -u)" -eq 0 ]]; then
    "${ROOT}/tests/lifecycle/rpm-lifecycle.sh"
    "${ROOT}/tests/lifecycle/rpm-repo.sh"
    "${ROOT}/tests/lifecycle/dnf-gpgcheck.sh"
    "${ROOT}/tests/fault/rollback.sh" rpm
  else
    echo "RPM lifecycle tests require root; build and repository publication completed."
  fi
fi

if command -v dpkg-buildpackage >/dev/null 2>&1; then
  echo "== DEB build =="
  "${SCRIPT_DIR}/build-deb.sh" 1.0.0 1.1.0
  "${SCRIPT_DIR}/generate-test-keys.sh"
  if command -v apt-ftparchive >/dev/null 2>&1; then
    FORGE_SIGN_REPO=1 "${SCRIPT_DIR}/build-apt-repo.sh"
  fi
  if [[ "$(id -u)" -eq 0 ]]; then
    "${ROOT}/tests/lifecycle/deb-lifecycle.sh"
    if command -v apt-ftparchive >/dev/null 2>&1; then
      "${ROOT}/tests/lifecycle/apt-repo.sh"
    fi
    "${ROOT}/tests/fault/rollback.sh" deb
  else
    echo "DEB lifecycle tests require root; build completed."
  fi
fi

echo "DEMO_OK"
