#!/usr/bin/env bash
# Publish a local RPM repository from built artifacts.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
REPO="${ROOT}/repos/rpm"
SRC="${ROOT}/dist/rpm"
SIGN="${FORGE_SIGN_REPO:-0}"
KEYDIR="${ROOT}/keys"

need_cmd rpm
mkdir -p "${REPO}"
rm -rf "${REPO:?}/"*
find "${SRC}" -maxdepth 1 -type f -name 'forge-ref-[0-9]*.rpm' ! -name '*.src.rpm' -exec cp -f {} "${REPO}/" \;

if command -v createrepo_c >/dev/null 2>&1; then
  log "generating metadata with createrepo_c"
  createrepo_c --simple-md-filenames --no-database "${REPO}"
  printf 'createrepo_c\n' > "${REPO}/METADATA_GENERATOR"
else
  log "createrepo_c not installed; using constrained fallback metadata generator"
  python3 "${SCRIPT_DIR}/createrepo_fallback.py" "${REPO}"
  printf 'fallback-python\n' > "${REPO}/METADATA_GENERATOR"
fi

if [[ "${SIGN}" == "1" ]]; then
  need_cmd gpg
  [[ -f "${KEYDIR}/forge-test-private.asc" ]] || die "signing key missing; run scripts/generate-test-keys.sh"
  export GNUPGHOME="$(forge_gnupghome)"
  mkdir -p "${GNUPGHOME}"
  chmod 0700 "${GNUPGHOME}"
  gpg --batch --import "${KEYDIR}/forge-test-public.asc" >/dev/null 2>&1 || true
  gpg --batch --import "${KEYDIR}/forge-test-private.asc" >/dev/null 2>&1 || true
  gpg --batch --yes --armor --detach-sign --local-user "FORGE Qualification Test Key" \
    --output "${REPO}/repodata/repomd.xml.asc" "${REPO}/repodata/repomd.xml"
  cp -f "${KEYDIR}/forge-test-public.asc" "${REPO}/RPM-GPG-KEY-FORGE-TEST"
fi

log "RPM repository ready at ${REPO}"
