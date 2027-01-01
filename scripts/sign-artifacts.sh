#!/usr/bin/env bash
# Sign release artifacts with the ephemeral qualification key.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
KEYDIR="${ROOT}/keys"
OUT="${ROOT}/dist/release"
mkdir -p "${OUT}"

need_cmd gpg
need_cmd sha256sum
[[ -f "${KEYDIR}/forge-test-private.asc" ]] || "${SCRIPT_DIR}/generate-test-keys.sh"
export GNUPGHOME="$(forge_gnupghome)"
mkdir -p "${GNUPGHOME}"
chmod 0700 "${GNUPGHOME}"
gpg --batch --import "${KEYDIR}/forge-test-public.asc" >/dev/null 2>&1 || true
gpg --batch --import "${KEYDIR}/forge-test-private.asc" >/dev/null 2>&1 || true

# Collect artifacts from whichever package families were built on this host.
: > "${OUT}/artifact-list.txt"
for artifact_dir in "${ROOT}/dist/rpm" "${ROOT}/dist/deb" "${ROOT}/dist/sources"; do
  [[ -d "${artifact_dir}" ]] || continue
  find "${artifact_dir}" -type f \
    \( -name '*.rpm' -o -name '*.deb' -o -name '*.tar.gz' \) | sort >> "${OUT}/artifact-list.txt"
done
sort -o "${OUT}/artifact-list.txt" "${OUT}/artifact-list.txt"

# RPM header signatures mutate package bytes, so they must happen before checksums.
# Rocky Linux 9 provides rpmsign; `rpm --addsign` is not a signing command there.
# Pass signing macros per invocation so an existing ~/.rpmmacros is preserved.
RPM_SIGN_DEFINES=(
  --define "_gpg_name FORGE Qualification Test Key"
  --define "_gpg_path ${GNUPGHOME}"
)
if command -v rpmsign >/dev/null 2>&1; then
  while IFS= read -r artifact; do
    [[ "${artifact}" == *.rpm ]] || continue
    rpmsign "${RPM_SIGN_DEFINES[@]}" --addsign "${artifact}"
  done < "${OUT}/artifact-list.txt"
elif command -v rpm >/dev/null 2>&1 && rpm --addsign --help >/dev/null 2>&1; then
  if rpm -q rpm-sign >/dev/null 2>&1; then
    while IFS= read -r artifact; do
      [[ "${artifact}" == *.rpm ]] || continue
      rpm "${RPM_SIGN_DEFINES[@]}" --addsign "${artifact}"
    done < "${OUT}/artifact-list.txt"
  else
    log "rpm-sign not installed; RPM header signing skipped"
  fi
fi

: > "${OUT}/SHA256SUMS"
while IFS= read -r artifact; do
  [[ -f "${artifact}" ]] || continue
  (
    cd "$(dirname "${artifact}")"
    sha256sum "$(basename "${artifact}")"
  ) >> "${OUT}/SHA256SUMS"
  gpg --batch --yes --armor --detach-sign --local-user "FORGE Qualification Test Key" \
    --output "${artifact}.asc" "${artifact}"
  gpg --verify "${artifact}.asc" "${artifact}"
done < "${OUT}/artifact-list.txt"

gpg --batch --yes --armor --detach-sign --local-user "FORGE Qualification Test Key" \
  --output "${OUT}/SHA256SUMS.asc" "${OUT}/SHA256SUMS"
gpg --verify "${OUT}/SHA256SUMS.asc" "${OUT}/SHA256SUMS"
log "signed artifacts and checksums"
