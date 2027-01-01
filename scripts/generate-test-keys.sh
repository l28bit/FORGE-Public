#!/usr/bin/env bash
# Generate an ephemeral qualification signing key. Never commit the private key.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
KEYDIR="${ROOT}/keys"
GNUPGHOME="$(forge_gnupghome)"

need_cmd gpg
mkdir -p "${GNUPGHOME}" "${KEYDIR}"
chmod 0700 "${GNUPGHOME}"
export GNUPGHOME

export_qualification_key() {
  local fingerprint
  fingerprint="$(gpg --batch --list-secret-keys --with-colons "forge-qualification@localhost" | awk -F: '/^fpr:/ {print $10; exit}')"
  [[ -n "${fingerprint}" ]] || die "qualification key fingerprint not found"
  gpg --armor --export "${fingerprint}" > "${KEYDIR}/forge-test-public.asc"
  gpg --armor --export-secret-keys "${fingerprint}" > "${KEYDIR}/forge-test-private.asc"
  chmod 0600 "${KEYDIR}/forge-test-private.asc"
}

if [[ -f "${KEYDIR}/forge-test-private.asc" && -f "${KEYDIR}/forge-test-public.asc" ]]; then
  gpg --batch --import "${KEYDIR}/forge-test-public.asc" >/dev/null 2>&1 || true
  gpg --batch --import "${KEYDIR}/forge-test-private.asc" >/dev/null 2>&1 || true
  export_qualification_key
  log "test signing key already present"
  exit 0
fi

cat > "${KEYDIR}/gpg-batch" <<'EOF'
%no-protection
Key-Type: RSA
Key-Length: 3072
Name-Real: FORGE Qualification Test Key
Name-Email: forge-qualification@localhost
Expire-Date: 30d
%commit
EOF

gpg --batch --generate-key "${KEYDIR}/gpg-batch"
export_qualification_key
log "generated ephemeral test signing key in ${KEYDIR}"
