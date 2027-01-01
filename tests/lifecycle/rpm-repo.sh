#!/usr/bin/env bash
# Install and upgrade forge-ref from a local RPM repository.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/../../scripts/lib.sh"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
RESULT_DIR="${FORGE_RESULT_DIR:-${ROOT}/qualification/results}"
mkdir -p "${RESULT_DIR}"
RESULT_FILE="${RESULT_DIR}/rpm-repo.jsonl"
REPO="${ROOT}/repos/rpm"

record() {
  python3 - "$1" "$2" "$3" "$RESULT_FILE" <<'PY'
import json, sys, time
name, status, detail, path = sys.argv[1:]
with open(path, "a", encoding="utf-8") as handle:
    handle.write(json.dumps({"suite":"rpm-repo","name":name,"status":status,"detail":detail,"ts":int(time.time())})+"\n")
print(f"{status} {name}: {detail}")
PY
}
fail() { record "$1" "FAILED" "$2"; exit 1; }

[[ "$(id -u)" -eq 0 ]] || { echo "must run as root" >&2; exit 1; }
[[ -f "${REPO}/repodata/repomd.xml" ]] || fail "metadata" "repomd.xml missing"

REPOFILE=/etc/yum.repos.d/forge-qualification.repo
PUBKEY="${ROOT}/keys/forge-test-public.asc"
[[ -f "${PUBKEY}" ]] || fail "public-key" "qualification public key missing"
# DNF gpgkey retrieval does not reliably decode file:// URLs whose path contains spaces.
KEYCOPY="/var/tmp/forge-qualification-public.asc"
cp -f "${PUBKEY}" "${KEYCOPY}"
chmod 0644 "${KEYCOPY}"
rpm --import "${PUBKEY}"
cat > "${REPOFILE}" <<EOF
[forge-qualification]
name=FORGE Qualification
baseurl=$(forge_file_url "${REPO}")
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=$(forge_file_url "${KEYCOPY}")
EOF

rpm -e forge-ref >/dev/null 2>&1 || true
dnf -y --disablerepo='*' --enablerepo=forge-qualification install forge-ref-1.0.0 \
  && record "repo-install" "PASSED" "installed 1.0.0 from local repo" \
  || fail "repo-install" "dnf install from local repo failed"

dnf -y --disablerepo='*' --enablerepo=forge-qualification upgrade forge-ref \
  && forge-ref version | grep -qx '1.1.0' \
  && record "repo-upgrade" "PASSED" "upgraded to 1.1.0 from local repo" \
  || fail "repo-upgrade" "dnf upgrade from local repo failed"

if [[ -f "${REPO}/repodata/repomd.xml.asc" ]]; then
  export GNUPGHOME="${GNUPGHOME:-/var/tmp/forge-qualification-gnupg}"
  mkdir -p "${GNUPGHOME}"
  chmod 0700 "${GNUPGHOME}"
  gpg --batch --import "${ROOT}/keys/forge-test-public.asc" >/dev/null
  gpg --verify "${REPO}/repodata/repomd.xml.asc" "${REPO}/repodata/repomd.xml" \
    && record "signed-metadata" "PASSED" "repomd.xml signature verified" \
    || fail "signed-metadata" "repomd.xml signature failed"
  # Mutate the armored signature body rather than appending trailing bytes.
  python3 - "${REPO}/repodata/repomd.xml.asc" /tmp/forge-bad.asc <<'PY'
from pathlib import Path
import sys
src, dst = Path(sys.argv[1]), Path(sys.argv[2])
text = src.read_text(encoding="utf-8")
text = text.replace("BEGIN PGP SIGNATURE", "BEGIN PGP SIGNATURE", 1)
lines = text.splitlines()
for i, line in enumerate(lines):
    if line and not line.startswith("-") and "PGP" not in line and len(line) > 8:
        lines[i] = ("A" if line[0] != "A" else "B") + line[1:]
        break
dst.write_text("\n".join(lines) + "\n", encoding="utf-8")
PY
  if gpg --verify /tmp/forge-bad.asc "${REPO}/repodata/repomd.xml" >/dev/null 2>&1; then
    fail "invalid-signature" "tampered metadata signature was accepted"
  else
    record "invalid-signature" "PASSED" "tampered metadata signature rejected"
  fi
  rm -f /tmp/forge-bad.asc
else
  record "signed-metadata" "SKIPPED" "repository metadata was not signed in this run"
  record "invalid-signature" "SKIPPED" "no signed metadata available"
fi

dnf -y remove forge-ref >/dev/null
rm -f "${REPOFILE}" "${KEYCOPY}"
record "suite-complete" "PASSED" "rpm repo tests finished"
