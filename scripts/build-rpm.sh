#!/usr/bin/env bash
# Build RPM artifacts for one or more forge-ref versions.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
VERSIONS=("${@:-$(forge_version)}")
# Build on a Linux filesystem. DrvFs/9p mounts force mode 0777 and break RPM payload metadata.
TOPDIR="${FORGE_RPM_TOPDIR:-/var/tmp/forge-rpmbuild}"
OUTDIR="${ROOT}/dist/rpm"
SPEC_SRC="${ROOT}/packaging/rpm/forge-ref.spec"

need_cmd rpmbuild
need_cmd rpm
# Match the deterministic source-archive timestamp unless the caller overrides it.
export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-1700000000}"
mkdir -p "${TOPDIR}"/{BUILD,RPMS,SOURCES,SPECS,SRPMS} "${OUTDIR}"

build_one() {
  local version="$1"
  log "building RPM ${version}"
  "${SCRIPT_DIR}/make-source-archive.sh" "${version}" >/dev/null
  cp -f "${ROOT}/dist/sources/forge-ref-${version}.tar.gz" "${TOPDIR}/SOURCES/"

  local spec="${TOPDIR}/SPECS/forge-ref-${version}.spec"
  sed "s/%{forge_version}/${version}/g" "${SPEC_SRC}" > "${spec}"
  # The spec uses %{forge_version} as a macro placeholder; define it for rpmbuild.
  rpmbuild -ba \
    --define "_topdir ${TOPDIR}" \
    --define "forge_version ${version}" \
    --define "dist %{nil}" \
    "${spec}"

  find "${TOPDIR}/RPMS" "${TOPDIR}/SRPMS" -type f -name "forge-ref-${version}-*.rpm" -exec cp -f {} "${OUTDIR}/" \;
}

for version in "${VERSIONS[@]}"; do
  build_one "${version}"
done

log "RPM artifacts:"
find "${OUTDIR}" -type f -name '*.rpm' | sort
