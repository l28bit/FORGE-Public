#!/usr/bin/env bash
# DNF client verification with package and repository signature checks enabled.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/../../scripts/lib.sh"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
RESULT_DIR="${FORGE_RESULT_DIR:-${ROOT}/qualification/results}"
mkdir -p "${RESULT_DIR}"
RESULT_FILE="${RESULT_DIR}/dnf-gpgcheck.jsonl"
REPO="${ROOT}/repos/rpm"
PUBKEY="${ROOT}/keys/forge-test-public.asc"

record() {
  python3 - "$1" "$2" "$3" "$RESULT_FILE" <<'PY'
import json, sys, time
name, status, detail, path = sys.argv[1:]
with open(path, "a", encoding="utf-8") as handle:
    handle.write(json.dumps({"suite":"dnf-gpgcheck","name":name,"status":status,"detail":detail,"ts":int(time.time())})+"\n")
print(f"{status} {name}: {detail}")
PY
}
fail() { record "$1" "FAILED" "$2"; exit 1; }

[[ "$(id -u)" -eq 0 ]] || { echo "must run as root" >&2; exit 1; }
[[ -f "${REPO}/repodata/repomd.xml" ]] || fail "metadata" "repomd.xml missing"
[[ -f "${PUBKEY}" ]] || fail "public-key" "qualification public key missing"
[[ -f "${REPO}/repodata/repomd.xml.asc" ]] || fail "signed-metadata" "repomd.xml.asc missing"

: > "${RESULT_FILE}"
# DNF gpgkey retrieval does not reliably decode file:// URLs whose path contains spaces.
KEYCOPY="/var/tmp/forge-qualification-public.asc"
cp -f "${PUBKEY}" "${KEYCOPY}"
chmod 0644 "${KEYCOPY}"
rpm --import "${PUBKEY}"

REPOFILE=/etc/yum.repos.d/forge-qualification-gpg.repo
cat > "${REPOFILE}" <<EOF
[forge-qualification-gpg]
name=FORGE Qualification GPG
baseurl=$(forge_file_url "${REPO}")
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=$(forge_file_url "${KEYCOPY}")
EOF

cleanup() {
  dnf -y remove forge-ref >/dev/null 2>&1 || true
  rm -f "${REPOFILE}" "${KEYCOPY}"
}
trap cleanup EXIT

rpm -e forge-ref >/dev/null 2>&1 || true
dnf -y --disablerepo='*' --enablerepo=forge-qualification-gpg install forge-ref-1.0.0 \
  && record "repo-gpgcheck-install" "PASSED" "dnf install 1.0.0 with gpgcheck=1 and repo_gpgcheck=1" \
  || fail "repo-gpgcheck-install" "signed dnf install failed"

dnf -y --disablerepo='*' --enablerepo=forge-qualification-gpg upgrade forge-ref \
  && forge-ref version | grep -qx '1.1.0' \
  && record "repo-gpgcheck-upgrade" "PASSED" "dnf upgrade to 1.1.0 with gpgcheck=1 and repo_gpgcheck=1" \
  || fail "repo-gpgcheck-upgrade" "signed dnf upgrade failed"

record "suite-complete" "PASSED" "DNF client signature checks finished"
