#!/usr/bin/env bash
# Publish a local APT repository from built artifacts.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
REPO="${ROOT}/repos/apt"
POOL="${REPO}/pool/main/f/forge-ref"
SRC="${ROOT}/dist/deb"
SIGN="${FORGE_SIGN_REPO:-0}"
KEYDIR="${ROOT}/keys"

need_cmd apt-ftparchive
need_cmd gzip
mkdir -p "${POOL}" "${REPO}/dists/stable/main/binary-all"
find "${SRC}" -maxdepth 1 -type f -name 'forge-ref_*.deb' -exec cp -f {} "${POOL}/" \;

(
  cd "${REPO}"
  apt-ftparchive packages pool > dists/stable/main/binary-all/Packages
  gzip -9nc dists/stable/main/binary-all/Packages > dists/stable/main/binary-all/Packages.gz
  apt-ftparchive \
    -o APT::FTPArchive::Release::Origin="FORGE" \
    -o APT::FTPArchive::Release::Label="FORGE Qualification" \
    -o APT::FTPArchive::Release::Suite="stable" \
    -o APT::FTPArchive::Release::Codename="stable" \
    -o APT::FTPArchive::Release::Architectures="all" \
    -o APT::FTPArchive::Release::Components="main" \
    release dists/stable > dists/stable/Release
)

if [[ "${SIGN}" == "1" ]]; then
  need_cmd gpg
  [[ -f "${KEYDIR}/forge-test-private.asc" ]] || die "signing key missing; run scripts/generate-test-keys.sh"
  export GNUPGHOME="$(forge_gnupghome)"
  mkdir -p "${GNUPGHOME}"
  chmod 0700 "${GNUPGHOME}"
  gpg --batch --import "${KEYDIR}/forge-test-public.asc" >/dev/null 2>&1 || true
  gpg --batch --import "${KEYDIR}/forge-test-private.asc" >/dev/null 2>&1 || true
  gpg --batch --yes --armor --detach-sign --local-user "FORGE Qualification Test Key" \
    --output "${REPO}/dists/stable/Release.gpg" "${REPO}/dists/stable/Release"
  gpg --batch --yes --clearsign --local-user "FORGE Qualification Test Key" \
    --output "${REPO}/dists/stable/InRelease" "${REPO}/dists/stable/Release"
  cp -f "${KEYDIR}/forge-test-public.asc" "${REPO}/forge-test-public.asc"
fi

log "APT repository ready at ${REPO}"
