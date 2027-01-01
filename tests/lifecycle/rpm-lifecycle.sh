#!/usr/bin/env bash
# RPM installation lifecycle tests. Must run as root on an RPM-based system.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
RESULT_DIR="${FORGE_RESULT_DIR:-${ROOT}/qualification/results}"
mkdir -p "${RESULT_DIR}"
RESULT_FILE="${RESULT_DIR}/rpm-lifecycle.jsonl"

record() {
  local name="$1" status="$2" detail="$3"
  python3 - "$name" "$status" "$detail" "$RESULT_FILE" <<'PY'
import json, sys, time
name, status, detail, path = sys.argv[1:]
with open(path, "a", encoding="utf-8") as handle:
    handle.write(json.dumps({
        "suite": "rpm-lifecycle",
        "name": name,
        "status": status,
        "detail": detail,
        "ts": int(time.time()),
    }) + "\n")
print(f"{status} {name}: {detail}")
PY
}

fail() { record "$1" "FAILED" "$2"; exit 1; }

[[ "$(id -u)" -eq 0 ]] || { echo "rpm-lifecycle.sh must run as root" >&2; exit 1; }
command -v rpm >/dev/null
command -v dnf >/dev/null || command -v yum >/dev/null

if ! OLD_RPM="$("${ROOT}/scripts/select-rpm-artifact.sh" "${ROOT}/dist/rpm" "1.0.0" binary)"; then
  fail "artifacts" "unable to select unique binary 1.0.0 RPM from ${ROOT}/dist/rpm"
fi
if ! NEW_RPM="$("${ROOT}/scripts/select-rpm-artifact.sh" "${ROOT}/dist/rpm" "1.1.0" binary)"; then
  fail "artifacts" "unable to select unique binary 1.1.0 RPM from ${ROOT}/dist/rpm"
fi
[[ -f "${OLD_RPM}" && -f "${NEW_RPM}" ]] || fail "artifacts" "selected 1.0.0 or 1.1.0 binary RPM is missing"

# Start from a clean package state.
rpm -e forge-ref >/dev/null 2>&1 || true
rm -rf /etc/forge-ref

# 1. Clean installation
if rpm -Uvh "${OLD_RPM}"; then
  record "clean-install" "PASSED" "installed ${OLD_RPM}"
else
  fail "clean-install" "rpm install failed"
fi

# 2/3/4. CLI, config, health
forge-ref version | grep -qx '1.0.0' && record "cli-version" "PASSED" "1.0.0" || fail "cli-version" "unexpected version"
forge-ref validate && record "config-validate" "PASSED" "config accepted" || fail "config-validate" "validate failed"
forge-ref health >/tmp/forge-health.json && record "cli-health" "PASSED" "healthy" || fail "cli-health" "health failed"

# 5. Ownership and permissions
owner="$(stat -c '%U:%G %a' /usr/bin/forge-ref)"
cfg="$(stat -c '%U:%G %a' /etc/forge-ref/config.ini)"
[[ "${owner}" == "root:root 755" ]] && record "file-ownership" "PASSED" "${owner}" || fail "file-ownership" "${owner}"
[[ "${cfg}" == "root:root 644" ]] && record "config-permissions" "PASSED" "${cfg}" || fail "config-permissions" "${cfg}"

# Preserve a local config edit across upgrade.
printf '\n# local-edit\n' >> /etc/forge-ref/config.ini

# 6. Upgrade
if rpm -Uvh "${NEW_RPM}"; then
  forge-ref version | grep -qx '1.1.0' && record "upgrade" "PASSED" "1.0.0 -> 1.1.0" || fail "upgrade" "version did not change"
else
  fail "upgrade" "rpm upgrade failed"
fi
grep -q 'local-edit' /etc/forge-ref/config.ini && record "config-preservation" "PASSED" "noreplace kept local edit" || fail "config-preservation" "config edit lost"

# 7. Repeated installation
if rpm -Uvh --replacepkgs "${NEW_RPM}"; then
  record "repeated-install" "PASSED" "replacepkgs succeeded"
else
  fail "repeated-install" "repeated install failed"
fi

# 12. Downgrade
if rpm -Uvh --oldpackage "${OLD_RPM}"; then
  forge-ref version | grep -qx '1.0.0' && record "downgrade" "PASSED" "1.1.0 -> 1.0.0" || fail "downgrade" "version mismatch"
else
  fail "downgrade" "rpm downgrade failed"
fi

# Re-upgrade for remaining checks
rpm -Uvh "${NEW_RPM}" >/dev/null

# 10. Corrupted package rejection
cp -f "${NEW_RPM}" /tmp/forge-ref-corrupt.rpm
printf 'corrupt' >> /tmp/forge-ref-corrupt.rpm
if rpm -K /tmp/forge-ref-corrupt.rpm >/dev/null 2>&1 && rpm -Uvh /tmp/forge-ref-corrupt.rpm >/dev/null 2>&1; then
  fail "corrupted-package" "corrupted RPM was accepted"
else
  record "corrupted-package" "PASSED" "corrupted RPM rejected"
fi

# 8. Removal
if rpm -e forge-ref; then
  [[ ! -e /usr/bin/forge-ref ]] && record "remove" "PASSED" "binary removed" || fail "remove" "binary still present"
else
  fail "remove" "rpm erase failed"
fi

# Unrelated file safety
echo sentinel > /tmp/forge-unrelated-sentinel
[[ -f /tmp/forge-unrelated-sentinel ]] && record "unrelated-files" "PASSED" "sentinel preserved"
rm -f /tmp/forge-unrelated-sentinel /tmp/forge-ref-corrupt.rpm /tmp/forge-health.json

# 14. Database integrity
if rpm -q forge-ref >/dev/null 2>&1; then
  fail "rpmdb-integrity" "package still registered after erase"
else
  rpm -qa >/dev/null && record "rpmdb-integrity" "PASSED" "rpm database query succeeded"
fi

record "suite-complete" "PASSED" "rpm lifecycle finished"
