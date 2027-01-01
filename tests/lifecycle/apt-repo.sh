#!/usr/bin/env bash
# Install and upgrade forge-ref from a local APT repository.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/../../scripts/lib.sh"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
RESULT_DIR="${FORGE_RESULT_DIR:-${ROOT}/qualification/results}"
mkdir -p "${RESULT_DIR}"
RESULT_FILE="${RESULT_DIR}/apt-repo.jsonl"
REPO="${ROOT}/repos/apt"

record() {
  python3 - "$1" "$2" "$3" "$RESULT_FILE" <<'PY'
import json, sys, time
name, status, detail, path = sys.argv[1:]
with open(path, "a", encoding="utf-8") as handle:
    handle.write(json.dumps({"suite":"apt-repo","name":name,"status":status,"detail":detail,"ts":int(time.time())})+"\n")
print(f"{status} {name}: {detail}")
PY
}
fail() { record "$1" "FAILED" "$2"; exit 1; }

[[ "$(id -u)" -eq 0 ]] || { echo "must run as root" >&2; exit 1; }
[[ -f "${REPO}/dists/stable/Release" ]] || fail "metadata" "Release file missing"

LIST=/etc/apt/sources.list.d/forge-qualification.list
KEYRING=/etc/apt/trusted.gpg.d/forge-qualification.gpg

cleanup() {
  rm -f "${LIST}" "${KEYRING}"
  apt-get update -o Dir::Etc::sourcelist="${LIST}" -o Dir::Etc::sourceparts='-' >/dev/null 2>&1 || true
}
trap cleanup EXIT

if [[ -f "${REPO}/forge-test-public.asc" ]]; then
  gpg --dearmor < "${REPO}/forge-test-public.asc" > "${KEYRING}"
  echo "deb [signed-by=${KEYRING}] $(forge_file_url "${REPO}") stable main" > "${LIST}"
else
  echo "deb [trusted=yes] $(forge_file_url "${REPO}") stable main" > "${LIST}"
fi

# Isolate this client to the local repo plus existing system sources needed for python3.
apt-get update -o Dir::Etc::sourcelist="${LIST}" -o Dir::Etc::sourceparts='-' -o APT::Get::List-Cleanup=0

dpkg --purge forge-ref >/dev/null 2>&1 || true
apt-get install -y --allow-downgrades forge-ref=1.0.0-1 \
  && record "repo-install" "PASSED" "installed 1.0.0-1 from local APT repo" \
  || fail "repo-install" "apt install from local repo failed"

apt-get install -y forge-ref=1.1.0-1 \
  && forge-ref version | grep -qx '1.1.0' \
  && record "repo-upgrade" "PASSED" "upgraded to 1.1.0-1 from local APT repo" \
  || fail "repo-upgrade" "apt upgrade from local repo failed"

if [[ -f "${REPO}/dists/stable/InRelease" ]]; then
  export GNUPGHOME="${GNUPGHOME:-/var/tmp/forge-qualification-gnupg}"
  mkdir -p "${GNUPGHOME}"
  chmod 0700 "${GNUPGHOME}"
  if [[ -f "${ROOT}/keys/forge-test-public.asc" ]]; then
    gpg --batch --import "${ROOT}/keys/forge-test-public.asc" >/dev/null
  fi
  gpg --verify "${REPO}/dists/stable/InRelease" \
    && record "signed-metadata" "PASSED" "InRelease verified" \
    || fail "signed-metadata" "InRelease verification failed"

  # Tamper with InRelease and confirm rejection.
  python3 - "${REPO}/dists/stable/InRelease" /tmp/InRelease.bad <<'PY'
from pathlib import Path
import sys
src, dst = Path(sys.argv[1]), Path(sys.argv[2])
lines = src.read_text(encoding="utf-8").splitlines()
for i, line in enumerate(lines):
    if line and not line.startswith("-") and "PGP" not in line and "Hash:" not in line and len(line) > 8:
        lines[i] = ("A" if line[0] != "A" else "B") + line[1:]
        break
dst.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  if gpg --verify /tmp/InRelease.bad >/dev/null 2>&1; then
    fail "invalid-signature" "tampered InRelease was accepted"
  else
    record "invalid-signature" "PASSED" "tampered InRelease rejected"
  fi
  rm -f /tmp/InRelease.bad

  # Untrusted key rejection: point apt at the repo without the signing key.
  rm -f "${KEYRING}"
  echo "deb [signed-by=/etc/apt/trusted.gpg.d/missing-forge.gpg] file:${REPO} stable main" > "${LIST}"
  if apt-get update -o Dir::Etc::sourcelist="${LIST}" -o Dir::Etc::sourceparts='-' >/tmp/forge-apt-untrusted.log 2>&1; then
    if grep -Eqi 'NO_PUBKEY|not signed|GPG error|is not signed' /tmp/forge-apt-untrusted.log; then
      record "untrusted-repo" "PASSED" "APT reported missing/untrusted signature"
    else
      fail "untrusted-repo" "APT update succeeded without a trusted key"
    fi
  else
    record "untrusted-repo" "PASSED" "APT rejected repository without trusted key"
  fi
else
  record "signed-metadata" "SKIPPED" "InRelease not present"
  record "invalid-signature" "SKIPPED" "InRelease not present"
  record "untrusted-repo" "SKIPPED" "repository was unsigned in this run"
fi

apt-get remove -y forge-ref >/dev/null || true
dpkg --purge forge-ref >/dev/null 2>&1 || true
record "suite-complete" "PASSED" "apt repo tests finished"
