#!/usr/bin/env bash
# Local security and lint checks that do not require network access.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
OUT="${ROOT}/qualification/results"
mkdir -p "${OUT}"
REPORT="${OUT}/security-scan.txt"
: > "${REPORT}"

scan() {
  printf '%s\n' "$*" | tee -a "${REPORT}"
}

scan "FORGE security scan"
scan "timestamp=$(date -u +%Y-%m-%dT%H:%M:%SZ)"

# Secret material must not be tracked.
# safe.directory is passed per invocation so WSL can scan a Windows-mounted tree
# without changing global git config.
if git -c "safe.directory=${ROOT}" -C "${ROOT}" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if git -c "safe.directory=${ROOT}" -C "${ROOT}" ls-files | grep -E 'keys/|BEGIN (RSA |OPENSSH |PRIVATE)|id_rsa|forge-test-private' ; then
    scan "FAILED tracked secret material"
    exit 1
  fi
  scan "PASSED no tracked private keys"
fi

# Shell scripts should use strict mode.
fail=0
while IFS= read -r script; do
  if ! grep -q 'set -euo pipefail' "${script}"; then
    scan "FAILED ${script} missing set -euo pipefail"
    fail=1
  fi
done < <(find "${ROOT}/scripts" "${ROOT}/tests" "${ROOT}/demo" -type f -name '*.sh' 2>/dev/null | sort)
if [[ "${fail}" -eq 0 ]]; then
  scan "PASSED shell strict mode"
else
  scan "FAILED shell strict mode"
  exit 1
fi

# Python application must not import third-party packages.
if grep -R --include='*.py' -E '^(import|from) (requests|flask|django|numpy)' "${ROOT}/src"; then
  scan "FAILED unexpected third-party imports"
  exit 1
fi
scan "PASSED stdlib-only runtime imports"

if command -v rpmlint >/dev/null 2>&1; then
  rpmlint "${ROOT}/dist/rpm/"*.noarch.rpm >> "${REPORT}" 2>&1 || scan "WARN rpmlint reported findings"
else
  scan "SKIPPED rpmlint not installed"
fi

if command -v lintian >/dev/null 2>&1; then
  lintian "${ROOT}/dist/deb/"*.deb >> "${REPORT}" 2>&1 || scan "WARN lintian reported findings"
else
  scan "SKIPPED lintian not installed"
fi

scan "online vulnerability databases: not executed by this offline script"
scan "see qualification/results/vuln-scan.json for the separately recorded OSV scan"
log "wrote ${REPORT}"
