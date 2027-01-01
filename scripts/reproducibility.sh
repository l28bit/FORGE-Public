#!/usr/bin/env bash
# Compare two independent unsigned builds of each supported package format.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
OUT="${ROOT}/qualification/results"
WORKDIR="${FORGE_REPRO_WORKDIR:-/var/tmp/forge-repro}"
export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-1700000000}"
mkdir -p "${OUT}" "${WORKDIR}"
REPORT="${OUT}/reproducibility.json"

need_cmd python3
need_cmd sha256sum

hash_file() {
  sha256sum "$1" | awk '{print $1}'
}

build_rpm_once() {
  local dest="$1"
  rm -rf "${WORKDIR}/rpm-top" "${dest}"
  mkdir -p "${dest}"
  FORGE_RPM_TOPDIR="${WORKDIR}/rpm-top" "${SCRIPT_DIR}/build-rpm.sh" 1.0.0 >/dev/null
  cp -f "${ROOT}/dist/rpm/forge-ref-1.0.0-1.noarch.rpm" "${dest}/"
  cp -f "${ROOT}/dist/rpm/forge-ref-1.0.0-1.src.rpm" "${dest}/"
}

build_deb_once() {
  local dest="$1"
  rm -rf "${WORKDIR}/deb-work" "${dest}"
  mkdir -p "${dest}"
  FORGE_DEB_WORKDIR="${WORKDIR}/deb-work" "${SCRIPT_DIR}/build-deb.sh" 1.0.0 >/dev/null
  cp -f "${ROOT}/dist/deb/forge-ref_1.0.0-1_all.deb" "${dest}/"
}

"${SCRIPT_DIR}/make-source-archive.sh" 1.0.0 >/dev/null
SRC_HASH_A="$(hash_file "${ROOT}/dist/sources/forge-ref-1.0.0.tar.gz")"
"${SCRIPT_DIR}/make-source-archive.sh" 1.0.0 >/dev/null
SRC_HASH_B="$(hash_file "${ROOT}/dist/sources/forge-ref-1.0.0.tar.gz")"

RPM_A=""
RPM_B=""
SRC_RPM_A=""
SRC_RPM_B=""
DEB_A=""
DEB_B=""

if command -v rpmbuild >/dev/null 2>&1; then
  build_rpm_once "${WORKDIR}/rpm-a"
  build_rpm_once "${WORKDIR}/rpm-b"
  RPM_A="$(hash_file "${WORKDIR}/rpm-a/forge-ref-1.0.0-1.noarch.rpm")"
  RPM_B="$(hash_file "${WORKDIR}/rpm-b/forge-ref-1.0.0-1.noarch.rpm")"
  SRC_RPM_A="$(hash_file "${WORKDIR}/rpm-a/forge-ref-1.0.0-1.src.rpm")"
  SRC_RPM_B="$(hash_file "${WORKDIR}/rpm-b/forge-ref-1.0.0-1.src.rpm")"
fi

if command -v dpkg-buildpackage >/dev/null 2>&1; then
  build_deb_once "${WORKDIR}/deb-a"
  build_deb_once "${WORKDIR}/deb-b"
  DEB_A="$(hash_file "${WORKDIR}/deb-a/forge-ref_1.0.0-1_all.deb")"
  DEB_B="$(hash_file "${WORKDIR}/deb-b/forge-ref_1.0.0-1_all.deb")"
fi

python3 - "${REPORT}" "${SOURCE_DATE_EPOCH}" \
  "${SRC_HASH_A}" "${SRC_HASH_B}" \
  "${RPM_A}" "${RPM_B}" "${SRC_RPM_A}" "${SRC_RPM_B}" \
  "${DEB_A}" "${DEB_B}" <<'PY'
import json, sys, time
(
    report, epoch,
    src_a, src_b,
    rpm_a, rpm_b, srpm_a, srpm_b,
    deb_a, deb_b,
) = sys.argv[1:]

def pair(name, left, right):
    if not left or not right:
        return {"format": name, "status": "SKIPPED", "reason": "toolchain not available on this host"}
    match = left == right
    return {
        "format": name,
        "status": "MATCH" if match else "DIFFER",
        "build_a": left,
        "build_b": right,
    }

payload = {
    "recorded_at": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
    "source_date_epoch": int(epoch),
    "unsigned": True,
    "note": "These hashes are unsigned build outputs. Cryptographic signing mutates package bytes and is reported separately.",
    "results": [
        pair("source-archive", src_a, src_b),
        pair("rpm-binary", rpm_a, rpm_b),
        pair("rpm-source", srpm_a, srpm_b),
        pair("deb", deb_a, deb_b),
    ],
}
with open(report, "w", encoding="utf-8") as handle:
    json.dump(payload, handle, indent=2)
    handle.write("\n")
print(json.dumps(payload, indent=2))
if any(item["status"] == "DIFFER" for item in payload["results"]):
    sys.exit(1)
PY
