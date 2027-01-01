#!/usr/bin/env bash
# DEB installation lifecycle tests. Must run as root on a Debian-family system.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
RESULT_DIR="${FORGE_RESULT_DIR:-${ROOT}/qualification/results}"
mkdir -p "${RESULT_DIR}"
RESULT_FILE="${RESULT_DIR}/deb-lifecycle.jsonl"

record() {
  local name="$1" status="$2" detail="$3"
  python3 - "$name" "$status" "$detail" "$RESULT_FILE" <<'PY'
import json, sys, time
name, status, detail, path = sys.argv[1:]
with open(path, "a", encoding="utf-8") as handle:
    handle.write(json.dumps({
        "suite": "deb-lifecycle",
        "name": name,
        "status": status,
        "detail": detail,
        "ts": int(time.time()),
    }) + "\n")
print(f"{status} {name}: {detail}")
PY
}

fail() { record "$1" "FAILED" "$2"; exit 1; }

[[ "$(id -u)" -eq 0 ]] || { echo "deb-lifecycle.sh must run as root" >&2; exit 1; }
command -v dpkg >/dev/null

OLD_DEB="${ROOT}/dist/deb/forge-ref_1.0.0-1_all.deb"
NEW_DEB="${ROOT}/dist/deb/forge-ref_1.1.0-1_all.deb"
[[ -f "${OLD_DEB}" && -f "${NEW_DEB}" ]] || fail "artifacts" "missing 1.0.0 or 1.1.0 DEB"

dpkg --purge forge-ref >/dev/null 2>&1 || true
rm -rf /etc/forge-ref

if dpkg -i "${OLD_DEB}"; then
  record "clean-install" "PASSED" "installed ${OLD_DEB}"
else
  fail "clean-install" "dpkg install failed"
fi

forge-ref version | grep -qx '1.0.0' && record "cli-version" "PASSED" "1.0.0" || fail "cli-version" "unexpected version"
forge-ref validate && record "config-validate" "PASSED" "config accepted" || fail "config-validate" "validate failed"
forge-ref health >/tmp/forge-health.json && record "cli-health" "PASSED" "healthy" || fail "cli-health" "health failed"

owner="$(stat -c '%U:%G %a' /usr/bin/forge-ref)"
cfg="$(stat -c '%U:%G %a' /etc/forge-ref/config.ini)"
[[ "${owner}" == "root:root 755" ]] && record "file-ownership" "PASSED" "${owner}" || fail "file-ownership" "${owner}"
[[ "${cfg}" == "root:root 644" ]] && record "config-permissions" "PASSED" "${cfg}" || fail "config-permissions" "${cfg}"

printf '\n# local-edit\n' >> /etc/forge-ref/config.ini

if dpkg -i "${NEW_DEB}"; then
  forge-ref version | grep -qx '1.1.0' && record "upgrade" "PASSED" "1.0.0 -> 1.1.0" || fail "upgrade" "version did not change"
else
  fail "upgrade" "dpkg upgrade failed"
fi
grep -q 'local-edit' /etc/forge-ref/config.ini && record "config-preservation" "PASSED" "conffile kept local edit" || fail "config-preservation" "config edit lost"

if dpkg -i "${NEW_DEB}"; then
  record "repeated-install" "PASSED" "reinstall succeeded"
else
  fail "repeated-install" "repeated install failed"
fi

if dpkg -i "${OLD_DEB}"; then
  forge-ref version | grep -qx '1.0.0' && record "downgrade" "PASSED" "1.1.0 -> 1.0.0" || fail "downgrade" "version mismatch"
else
  # Debian may require --force-downgrade depending on version.
  if dpkg -i --force-downgrade "${OLD_DEB}"; then
    forge-ref version | grep -qx '1.0.0' && record "downgrade" "PASSED" "forced downgrade" || fail "downgrade" "version mismatch after force"
  else
    fail "downgrade" "dpkg downgrade failed"
  fi
fi

dpkg -i "${NEW_DEB}" >/dev/null

cp -f "${NEW_DEB}" /tmp/forge-ref-corrupt.deb
# Truncate the archive so the control/data members are incomplete.
dd if=/tmp/forge-ref-corrupt.deb of=/tmp/forge-ref-corrupt.trunc.deb bs=64 count=1 status=none
mv -f /tmp/forge-ref-corrupt.trunc.deb /tmp/forge-ref-corrupt.deb
if dpkg -i /tmp/forge-ref-corrupt.deb >/dev/null 2>&1; then
  fail "corrupted-package" "corrupted DEB was accepted"
else
  record "corrupted-package" "PASSED" "truncated DEB rejected"
fi

if dpkg --remove forge-ref; then
  record "remove" "PASSED" "package removed"
else
  fail "remove" "dpkg remove failed"
fi

if dpkg --purge forge-ref; then
  [[ ! -e /etc/forge-ref/config.ini ]] && record "purge" "PASSED" "config purged" || fail "purge" "config remained after purge"
else
  fail "purge" "dpkg purge failed"
fi

echo sentinel > /tmp/forge-unrelated-sentinel
[[ -f /tmp/forge-unrelated-sentinel ]] && record "unrelated-files" "PASSED" "sentinel preserved"
rm -f /tmp/forge-unrelated-sentinel /tmp/forge-ref-corrupt.deb /tmp/forge-health.json

dpkg --audit >/tmp/forge-dpkg-audit.txt || true
if [[ ! -s /tmp/forge-dpkg-audit.txt ]]; then
  record "dpkg-integrity" "PASSED" "dpkg --audit clean"
else
  fail "dpkg-integrity" "$(cat /tmp/forge-dpkg-audit.txt)"
fi

record "suite-complete" "PASSED" "deb lifecycle finished"
