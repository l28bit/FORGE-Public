#!/usr/bin/env bash
# Fault-injection and recovery tests using real package-manager state.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
RESULT_DIR="${FORGE_RESULT_DIR:-${ROOT}/qualification/results}"
mkdir -p "${RESULT_DIR}"
RESULT_FILE="${RESULT_DIR}/fault-recovery.jsonl"
FAMILY="${1:-}"

record() {
  python3 - "$1" "$2" "$3" "$RESULT_FILE" <<'PY'
import json, sys, time
name, status, detail, path = sys.argv[1:]
with open(path, "a", encoding="utf-8") as handle:
    handle.write(json.dumps({"suite":"fault-recovery","name":name,"status":status,"detail":detail,"ts":int(time.time())})+"\n")
print(f"{status} {name}: {detail}")
PY
}
fail() { record "$1" "FAILED" "$2"; exit 1; }

[[ "$(id -u)" -eq 0 ]] || { echo "must run as root" >&2; exit 1; }

if [[ -z "${FAMILY}" ]]; then
  if command -v rpm >/dev/null 2>&1 && [[ -f /etc/redhat-release || -f /etc/fedora-release ]]; then
    FAMILY=rpm
  elif command -v dpkg >/dev/null 2>&1; then
    FAMILY=deb
  else
    fail "detect-family" "unable to detect package family"
  fi
fi

if [[ "${FAMILY}" == "rpm" ]]; then
  if ! OLD="$("${ROOT}/scripts/select-rpm-artifact.sh" "${ROOT}/dist/rpm" "1.0.0" binary)"; then
    fail "artifacts" "unable to select unique binary 1.0.0 RPM from ${ROOT}/dist/rpm"
  fi
  if ! NEW="$("${ROOT}/scripts/select-rpm-artifact.sh" "${ROOT}/dist/rpm" "1.1.0" binary)"; then
    fail "artifacts" "unable to select unique binary 1.1.0 RPM from ${ROOT}/dist/rpm"
  fi
  rpm -e forge-ref >/dev/null 2>&1 || true
  rpm -Uvh "${OLD}" >/dev/null
  before="$(rpm -q forge-ref)"
  record "state-before-upgrade-fault" "PASSED" "${before}"

  # Inject a broken upgrade artifact.
  cp -f "${NEW}" /tmp/forge-broken.rpm
  printf 'broken' >> /tmp/forge-broken.rpm
  if rpm -Uvh /tmp/forge-broken.rpm >/dev/null 2>&1; then
    fail "upgrade-fault" "broken upgrade unexpectedly succeeded"
  fi
  after="$(rpm -q forge-ref)"
  [[ "${after}" == "${before}" ]] && record "upgrade-failure-handling" "PASSED" "state remained ${after}" || fail "upgrade-failure-handling" "state changed to ${after}"

  # Recover by installing the known-good new package, then rolling back.
  rpm -Uvh "${NEW}" >/dev/null
  rpm -Uvh --oldpackage "${OLD}" >/dev/null
  forge-ref version | grep -qx '1.0.0' && record "rollback" "PASSED" "restored 1.0.0" || fail "rollback" "rollback version mismatch"

  # Failed dependency resolution.
  if dnf -y install forge-ref-missing-dependency >/dev/null 2>&1; then
    fail "missing-dependency" "missing package unexpectedly installed"
  else
    record "missing-dependency" "PASSED" "resolution failed as expected"
  fi

  rpm -e forge-ref >/dev/null
  rm -f /tmp/forge-broken.rpm
elif [[ "${FAMILY}" == "deb" ]]; then
  OLD="${ROOT}/dist/deb/forge-ref_1.0.0-1_all.deb"
  NEW="${ROOT}/dist/deb/forge-ref_1.1.0-1_all.deb"
  dpkg --purge forge-ref >/dev/null 2>&1 || true
  dpkg -i "${OLD}" >/dev/null
  before="$(dpkg-query -W -f='${Version}' forge-ref)"
  record "state-before-upgrade-fault" "PASSED" "${before}"

  cp -f "${NEW}" /tmp/forge-broken.deb
  dd if=/tmp/forge-broken.deb of=/tmp/forge-broken.trunc.deb bs=64 count=1 status=none
  mv -f /tmp/forge-broken.trunc.deb /tmp/forge-broken.deb
  if dpkg -i /tmp/forge-broken.deb >/dev/null 2>&1; then
    fail "upgrade-fault" "broken upgrade unexpectedly succeeded"
  fi
  after="$(dpkg-query -W -f='${Version}' forge-ref)"
  [[ "${after}" == "${before}" ]] && record "upgrade-failure-handling" "PASSED" "state remained ${after}" || fail "upgrade-failure-handling" "state changed to ${after}"

  dpkg -i "${NEW}" >/dev/null
  dpkg -i --force-downgrade "${OLD}" >/dev/null
  forge-ref version | grep -qx '1.0.0' && record "rollback" "PASSED" "restored 1.0.0" || fail "rollback" "rollback version mismatch"

  if apt-get install -y forge-ref-missing-dependency >/dev/null 2>&1; then
    fail "missing-dependency" "missing package unexpectedly installed"
  else
    record "missing-dependency" "PASSED" "resolution failed as expected"
  fi

  dpkg --purge forge-ref >/dev/null
  rm -f /tmp/forge-broken.deb
else
  fail "detect-family" "unsupported family ${FAMILY}"
fi

record "suite-complete" "PASSED" "fault recovery finished for ${FAMILY}"
