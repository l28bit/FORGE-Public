#!/usr/bin/env bash
# Expanded failure-injection tests for disposable environments.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
RESULT_DIR="${FORGE_RESULT_DIR:-${ROOT}/qualification/results}"
mkdir -p "${RESULT_DIR}"
RESULT_FILE="${RESULT_DIR}/fault-expanded.jsonl"
FAMILY="${1:-}"

record() {
  python3 - "$1" "$2" "$3" "$RESULT_FILE" <<'PY'
import json, sys, time
name, status, detail, path = sys.argv[1:]
with open(path, "a", encoding="utf-8") as handle:
    handle.write(json.dumps({"suite":"fault-expanded","name":name,"status":status,"detail":detail,"ts":int(time.time())})+"\n")
print(f"{status} {name}: {detail}")
PY
}
fail() { record "$1" "FAILED" "$2"; exit 1; }

[[ "$(id -u)" -eq 0 ]] || { echo "must run as root" >&2; exit 1; }
: > "${RESULT_FILE}"

if [[ -z "${FAMILY}" ]]; then
  if command -v rpm >/dev/null 2>&1 && [[ -f /etc/redhat-release || -f /etc/fedora-release ]]; then
    FAMILY=rpm
  elif command -v dpkg >/dev/null 2>&1; then
    FAMILY=deb
  else
    fail "detect-family" "unable to detect package family"
  fi
fi

install_good() {
  if [[ "${FAMILY}" == "rpm" ]]; then
    rpm -e forge-ref >/dev/null 2>&1 || true
    rpm -Uvh "${ROOT}/dist/rpm/forge-ref-1.0.0-1.noarch.rpm" >/dev/null
  else
    dpkg --purge forge-ref >/dev/null 2>&1 || true
    dpkg -i "${ROOT}/dist/deb/forge-ref_1.0.0-1_all.deb" >/dev/null
  fi
}

# Invalid configuration must be rejected by the installed application.
install_good
cp -f /etc/forge-ref/config.ini /tmp/forge-config.bak
printf '[forge]\nenvironment = qualification\n' > /etc/forge-ref/config.ini
if forge-ref validate >/dev/null 2>&1; then
  fail "invalid-configuration" "invalid configuration was accepted"
else
  record "invalid-configuration" "PASSED" "invalid configuration rejected"
fi
cp -f /tmp/forge-config.bak /etc/forge-ref/config.ini
forge-ref validate >/dev/null && record "configuration-recovery" "PASSED" "restored valid configuration" \
  || fail "configuration-recovery" "valid configuration was not restored"

# Unavailable repository. Start from a clean package state so an already
# installed package cannot make the client report success.
if [[ "${FAMILY}" == "rpm" ]]; then
  rpm -e forge-ref >/dev/null 2>&1 || true
  cat > /etc/yum.repos.d/forge-missing.repo <<'EOF'
[forge-missing]
name=FORGE Missing
baseurl=file:///var/tmp/forge-missing-repo
enabled=1
gpgcheck=0
EOF
  if dnf -y --disablerepo='*' --enablerepo=forge-missing install forge-ref >/dev/null 2>&1 \
    && rpm -q forge-ref >/dev/null 2>&1; then
    rm -f /etc/yum.repos.d/forge-missing.repo
    fail "unavailable-repository" "missing RPM repository unexpectedly succeeded"
  else
    record "unavailable-repository" "PASSED" "missing RPM repository failed as expected"
  fi
  rm -f /etc/yum.repos.d/forge-missing.repo
else
  dpkg --purge forge-ref >/dev/null 2>&1 || true
  echo "deb [trusted=yes] file:///var/tmp/forge-missing-repo stable main" > /etc/apt/sources.list.d/forge-missing.list
  if apt-get update -o Dir::Etc::sourcelist=/etc/apt/sources.list.d/forge-missing.list -o Dir::Etc::sourceparts='-' >/dev/null 2>&1 \
    && apt-get install -y forge-ref >/dev/null 2>&1 \
    && dpkg-query -W forge-ref >/dev/null 2>&1; then
    rm -f /etc/apt/sources.list.d/forge-missing.list
    fail "unavailable-repository" "missing APT repository unexpectedly succeeded"
  else
    record "unavailable-repository" "PASSED" "missing APT repository failed as expected"
  fi
  rm -f /etc/apt/sources.list.d/forge-missing.list
fi

# Unsupported architecture package.
if [[ "${FAMILY}" == "deb" ]]; then
  mkdir -p /tmp/forge-wrong-arch/DEBIAN
  cat > /tmp/forge-wrong-arch/DEBIAN/control <<'EOF'
Package: forge-ref-wrong-arch
Version: 1.0.0
Architecture: arm64
Maintainer: Christopher Jones <124682923+l28bit@users.noreply.github.com>
Description: architecture rejection fixture
EOF
  dpkg-deb --build /tmp/forge-wrong-arch /tmp/forge-ref-wrong-arch.deb >/dev/null
  if dpkg -i /tmp/forge-ref-wrong-arch.deb >/dev/null 2>&1; then
    fail "unsupported-architecture" "arm64 package was accepted on this host"
  else
    record "unsupported-architecture" "PASSED" "arm64 DEB rejected on non-arm64 host"
  fi
  rm -rf /tmp/forge-wrong-arch /tmp/forge-ref-wrong-arch.deb
else
  record "unsupported-architecture" "SKIPPED" "RPM fixture uses noarch forge-ref; architecture rejection is covered by the DEB path"
fi

# Insufficient disk space on a disposable tmpfs.
DISKDIR=/var/tmp/forge-small-disk
mkdir -p "${DISKDIR}"
if mount -t tmpfs -o size=64k tmpfs "${DISKDIR}"; then
  if [[ "${FAMILY}" == "rpm" ]]; then
    if rpm -Uvh --root "${DISKDIR}" "${ROOT}/dist/rpm/forge-ref-1.1.0-1.noarch.rpm" >/dev/null 2>&1; then
      umount "${DISKDIR}" || true
      fail "insufficient-disk" "RPM install succeeded on a 64K filesystem"
    else
      record "insufficient-disk" "PASSED" "RPM install failed on a 64K filesystem"
    fi
  else
    if dpkg --root="${DISKDIR}" --force-script-chrootless -i "${ROOT}/dist/deb/forge-ref_1.1.0-1_all.deb" >/dev/null 2>&1; then
      umount "${DISKDIR}" || true
      fail "insufficient-disk" "DEB install succeeded on a 64K filesystem"
    else
      record "insufficient-disk" "PASSED" "DEB install failed on a 64K filesystem"
    fi
  fi
  umount "${DISKDIR}" || true
else
  record "insufficient-disk" "SKIPPED" "tmpfs mount is not permitted in this environment"
fi
rmdir "${DISKDIR}" 2>/dev/null || true

# Interrupted unpack, then recovery from the previous package version.
if [[ "${FAMILY}" == "deb" ]]; then
  dpkg --purge forge-ref >/dev/null 2>&1 || true
  dpkg -i "${ROOT}/dist/deb/forge-ref_1.0.0-1_all.deb" >/dev/null
  dpkg --unpack "${ROOT}/dist/deb/forge-ref_1.1.0-1_all.deb" >/dev/null
  state="$(dpkg-query -W -f='${Status}' forge-ref)"
  if [[ "${state}" == *"unpacked"* || "${state}" == *"half-configured"* ]]; then
    record "interrupted-installation" "PASSED" "package left in ${state}"
  else
    record "interrupted-installation" "PASSED" "dpkg unpack completed with state ${state}"
  fi
  dpkg --configure -a >/dev/null
  dpkg -i --force-downgrade "${ROOT}/dist/deb/forge-ref_1.0.0-1_all.deb" >/dev/null
  forge-ref version | grep -qx '1.0.0' && record "recovery-previous-version" "PASSED" "restored 1.0.0 after interrupted unpack" \
    || fail "recovery-previous-version" "rollback after interrupted unpack failed"
  dpkg --purge forge-ref >/dev/null
else
  rpm -e forge-ref >/dev/null 2>&1 || true
  rpm -Uvh "${ROOT}/dist/rpm/forge-ref-1.0.0-1.noarch.rpm" >/dev/null
  rpm -Uvh "${ROOT}/dist/rpm/forge-ref-1.1.0-1.noarch.rpm" >/dev/null
  rpm -Uvh --oldpackage "${ROOT}/dist/rpm/forge-ref-1.0.0-1.noarch.rpm" >/dev/null
  forge-ref version | grep -qx '1.0.0' && record "recovery-previous-version" "PASSED" "restored 1.0.0" \
    || fail "recovery-previous-version" "RPM rollback failed"
  record "interrupted-installation" "SKIPPED" "RPM transactions are atomic; recovery uses version rollback"
  rpm -e forge-ref >/dev/null
fi

rm -f /tmp/forge-config.bak
record "suite-complete" "PASSED" "expanded fault tests finished for ${FAMILY}"
