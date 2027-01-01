#!/usr/bin/env bash
# Build DEB artifacts for one or more forge-ref versions.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
VERSIONS=("${@:-$(forge_version)}")
OUTDIR="${ROOT}/dist/deb"
# Build on a Linux filesystem. DrvFs/9p mounts force mode 0777, which dpkg-deb rejects.
WORKDIR="${FORGE_DEB_WORKDIR:-/var/tmp/forge-deb-work}"

need_cmd dpkg-deb
need_cmd dpkg-buildpackage
# Match the deterministic source-archive timestamp unless the caller overrides it.
export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-1700000000}"
mkdir -p "${OUTDIR}" "${WORKDIR}"

have_debhelper() {
  command -v dh >/dev/null 2>&1
}

build_one() {
  local version="$1"
  local tree="${WORKDIR}/forge-ref-${version}"
  log "building DEB ${version}"
  rm -rf "${tree}"
  mkdir -p "${tree}"

  "${SCRIPT_DIR}/make-source-archive.sh" "${version}" >/dev/null
  tar -C "${WORKDIR}" -xzf "${ROOT}/dist/sources/forge-ref-${version}.tar.gz"
  # Archive extracts to forge-ref-${version}; rename if VERSION stamp differs from dirname.
  if [[ ! -d "${tree}" ]]; then
    die "source extract directory missing: ${tree}"
  fi

  mkdir -p "${tree}/debian"
  cp -a "${ROOT}/packaging/deb/debian/." "${tree}/debian/"
  find "${tree}/debian" -type f -exec chmod 0644 {} +
  chmod 0755 "${tree}/debian/rules" "${tree}/debian/postrm" 2>/dev/null || true
  printf '%s\n' "${version}" > "${tree}/VERSION"

  # Keep changelog version aligned with the requested package version.
  cat > "${tree}/debian/changelog" <<EOF
forge-ref (${version}-1) unstable; urgency=medium

  * Qualified packaging build for ${version}.

 -- Christopher Jones <124682923+l28bit@users.noreply.github.com>  Wed, 30 Dec 2026 12:00:00 -0600
EOF

  if have_debhelper; then
    log "using debhelper rules"
    (
      cd "${tree}"
      dpkg-buildpackage -us -uc -b
    )
    find "${WORKDIR}" -maxdepth 1 -type f -name "forge-ref_${version}-1_all.deb" -exec cp -f {} "${OUTDIR}/" \;
  else
    log "debhelper not available; using offline nodh rules"
    cp -f "${tree}/debian/rules.nodh" "${tree}/debian/rules"
    chmod 0755 "${tree}/debian/rules"
    (
      cd "${tree}"
      debian/rules clean || true
      debian/rules build
      debian/rules binary
    )
    find "${WORKDIR}" -maxdepth 1 -type f -name "forge-ref_${version}-1_all.deb" -exec cp -f {} "${OUTDIR}/" \;
  fi

  [[ -f "${OUTDIR}/forge-ref_${version}-1_all.deb" ]] || die "DEB artifact missing for ${version}"
}

for version in "${VERSIONS[@]}"; do
  build_one "${version}"
done

log "DEB artifacts:"
find "${OUTDIR}" -type f -name '*.deb' | sort
