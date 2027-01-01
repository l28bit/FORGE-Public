#!/usr/bin/env bash
# End-to-end qualification runner for the current Linux host.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
RESULT_DIR="${ROOT}/qualification/results"
LOG_DIR="${ROOT}/qualification/logs"
mkdir -p "${RESULT_DIR}" "${LOG_DIR}"
export FORGE_RESULT_DIR="${RESULT_DIR}"

START="$(date +%s)"
HOST_ID="$(. /etc/os-release; echo "${ID}-${VERSION_ID}")"
FAMILY="unknown"
if command -v rpm >/dev/null 2>&1 && command -v dnf >/dev/null 2>&1; then
  FAMILY="rpm"
elif command -v dpkg >/dev/null 2>&1; then
  FAMILY="deb"
fi

run_step() {
  local name="$1"
  shift
  local log="${LOG_DIR}/${name}.log"
  log "STEP ${name}"
  if "$@" >"${log}" 2>&1; then
    printf '{"step":"%s","status":"PASSED","log":"%s"}\n' "${name}" "${log}" >> "${RESULT_DIR}/steps.jsonl"
  else
    printf '{"step":"%s","status":"FAILED","log":"%s"}\n' "${name}" "${log}" >> "${RESULT_DIR}/steps.jsonl"
    cat "${log}" >&2 || true
    return 1
  fi
}

: > "${RESULT_DIR}/steps.jsonl"
rm -f "${RESULT_DIR}/"*.jsonl
: > "${RESULT_DIR}/steps.jsonl"

run_step unit make -C "${ROOT}" check
run_step source-archive "${SCRIPT_DIR}/make-source-archive.sh" "$(forge_version)"

if [[ "${FAMILY}" == "rpm" ]]; then
  run_step build-rpm "${SCRIPT_DIR}/build-rpm.sh" 1.0.0 1.1.0
elif [[ "${FAMILY}" == "deb" ]]; then
  run_step build-deb "${SCRIPT_DIR}/build-deb.sh" 1.0.0 1.1.0
else
  die "unsupported host family"
fi

run_step test-keys "${SCRIPT_DIR}/generate-test-keys.sh"
export FORGE_SIGN_REPO=1

if [[ "${FAMILY}" == "rpm" ]]; then
  run_step rpm-repo "${SCRIPT_DIR}/build-rpm-repo.sh"
  if [[ "$(id -u)" -eq 0 ]]; then
    run_step rpm-lifecycle "${ROOT}/tests/lifecycle/rpm-lifecycle.sh"
    run_step rpm-repo-test "${ROOT}/tests/lifecycle/rpm-repo.sh"
    run_step rpm-fault "${ROOT}/tests/fault/rollback.sh" rpm
  else
    printf '{"step":"rpm-lifecycle","status":"SKIPPED","detail":"root required"}\n' >> "${RESULT_DIR}/steps.jsonl"
  fi
fi

if [[ "${FAMILY}" == "deb" ]]; then
  run_step apt-repo "${SCRIPT_DIR}/build-apt-repo.sh"
  if [[ "$(id -u)" -eq 0 ]]; then
    run_step deb-lifecycle "${ROOT}/tests/lifecycle/deb-lifecycle.sh"
    run_step apt-repo-test "${ROOT}/tests/lifecycle/apt-repo.sh"
    run_step deb-fault "${ROOT}/tests/fault/rollback.sh" deb
  else
    printf '{"step":"deb-lifecycle","status":"SKIPPED","detail":"root required"}\n' >> "${RESULT_DIR}/steps.jsonl"
  fi
fi

run_step sign "${SCRIPT_DIR}/sign-artifacts.sh"
run_step sbom "${SCRIPT_DIR}/generate-sbom.sh"
run_step security "${SCRIPT_DIR}/security-scan.sh"

if command -v nix >/dev/null 2>&1; then
  run_step nix-flake nix flake check --print-build-logs
else
  printf '{"step":"nix-flake","status":"SKIPPED","detail":"nix not installed"}\n' >> "${RESULT_DIR}/steps.jsonl"
fi

python3 "${SCRIPT_DIR}/offline_qa.py" "${LOG_DIR}/"*.log --output "${RESULT_DIR}/offline-qa.json" >/dev/null

END="$(date +%s)"
python3 - "${RESULT_DIR}" "${HOST_ID}" "${FAMILY}" "$((END-START))" <<'PY'
import json, sys
from pathlib import Path
result_dir, host, family, elapsed = sys.argv[1:]
steps = []
path = Path(result_dir) / "steps.jsonl"
if path.exists():
    steps = [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]
summary = {
    "host": host,
    "family": family,
    "elapsed_seconds": int(elapsed),
    "passed": sum(1 for s in steps if s.get("status") == "PASSED"),
    "failed": sum(1 for s in steps if s.get("status") == "FAILED"),
    "skipped": sum(1 for s in steps if s.get("status") == "SKIPPED"),
    "steps": steps,
}
Path(result_dir, "summary.json").write_text(json.dumps(summary, indent=2) + "\n", encoding="utf-8")
print(json.dumps(summary, indent=2))
PY
