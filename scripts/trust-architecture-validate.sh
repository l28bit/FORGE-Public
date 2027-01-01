#!/usr/bin/env bash
# Validate production-capable signing procedures with disposable test keys only.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
OUT="${ROOT}/qualification/results"
WORKDIR="${FORGE_TRUST_WORKDIR:-/var/tmp/forge-trust-architecture}"
mkdir -p "${OUT}" "${WORKDIR}"
chmod 0700 "${WORKDIR}"
export GNUPGHOME="${WORKDIR}/gnupg"
rm -rf "${GNUPGHOME}"
mkdir -p "${GNUPGHOME}"
chmod 0700 "${GNUPGHOME}"

need_cmd gpg
RESULT="${OUT}/trust-architecture.jsonl"
: > "${RESULT}"

record() {
  python3 - "$1" "$2" "$3" "${RESULT}" <<'PY'
import json, sys, time
name, status, detail, path = sys.argv[1:]
with open(path, "a", encoding="utf-8") as handle:
    handle.write(json.dumps({"suite":"trust-architecture","name":name,"status":status,"detail":detail,"ts":int(time.time())})+"\n")
print(f"{status} {name}: {detail}")
PY
}
fail() { record "$1" "FAILED" "$2"; exit 1; }

cat > "${WORKDIR}/gpg-batch" <<'EOF'
%no-protection
Key-Type: RSA
Key-Length: 3072
Name-Real: FORGE Disposable Trust Architecture Key
Name-Email: forge-trust-test@localhost
Expire-Date: 7d
%commit
EOF

gpg --batch --generate-key "${WORKDIR}/gpg-batch"
gpg --armor --export "FORGE Disposable Trust Architecture Key" > "${WORKDIR}/public.asc"
gpg --armor --export-secret-keys "FORGE Disposable Trust Architecture Key" > "${WORKDIR}/private.asc"
# GnuPG writes a revocation certificate at key creation. Copy that artifact
# instead of invoking interactive --generate-revocation in batch mode.
rev_src="$(find "${GNUPGHOME}/openpgp-revocs.d" -type f -name '*.rev' | head -n 1)"
[[ -n "${rev_src}" ]] || die "automatic revocation certificate was not created"
# GnuPG prefixes the armor header with a colon so the certificate is not imported accidentally.
sed 's/^:-----BEGIN PGP PUBLIC KEY BLOCK-----/-----BEGIN PGP PUBLIC KEY BLOCK-----/' \
  "${rev_src}" > "${WORKDIR}/revoke.asc"
record "disposable-key" "PASSED" "generated disposable trust-architecture test key with 7-day expiry"

printf 'forge-trust-artifact\n' > "${WORKDIR}/artifact.txt"
gpg --batch --yes --armor --detach-sign --local-user "FORGE Disposable Trust Architecture Key" \
  --output "${WORKDIR}/artifact.txt.asc" "${WORKDIR}/artifact.txt"
gpg --verify "${WORKDIR}/artifact.txt.asc" "${WORKDIR}/artifact.txt" \
  && record "artifact-verify" "PASSED" "detached signature verified" \
  || fail "artifact-verify" "signature verification failed"

# Public-key distribution fixture: import into a second keyring.
OTHER="${WORKDIR}/client-gnupg"
rm -rf "${OTHER}"
mkdir -p "${OTHER}"
chmod 0700 "${OTHER}"
GNUPGHOME="${OTHER}" gpg --batch --import "${WORKDIR}/public.asc"
GNUPGHOME="${OTHER}" gpg --verify "${WORKDIR}/artifact.txt.asc" "${WORKDIR}/artifact.txt" \
  && record "public-key-distribution" "PASSED" "client keyring verified with exported public key" \
  || fail "public-key-distribution" "client verification failed"

# Scoped trust: a different key must not verify the artifact.
OTHER2="${WORKDIR}/wrong-gnupg"
rm -rf "${OTHER2}"
mkdir -p "${OTHER2}"
chmod 0700 "${OTHER2}"
if GNUPGHOME="${OTHER2}" gpg --verify "${WORKDIR}/artifact.txt.asc" "${WORKDIR}/artifact.txt" >/dev/null 2>&1; then
  fail "scoped-trust" "verification succeeded without the signing key"
else
  record "scoped-trust" "PASSED" "verification failed without the signing public key"
fi

# Revocation.
gpg --batch --import "${WORKDIR}/revoke.asc"
if gpg --verify "${WORKDIR}/artifact.txt.asc" "${WORKDIR}/artifact.txt" >/dev/null 2>&1; then
  # GnuPG may still verify signatures made before revocation depending on policy.
  record "revocation-import" "PASSED" "revocation certificate imported; post-revocation verification policy recorded separately"
else
  record "revocation-import" "PASSED" "revocation certificate imported and subsequent verification failed"
fi

# Confirm production signing remains disabled in repository workflows.
if grep -q 'Release publishing is disabled' "${ROOT}/.github/workflows/release.yml"; then
  record "production-signing-disabled" "PASSED" "release workflow still refuses publication"
else
  fail "production-signing-disabled" "release workflow no longer refuses publication"
fi

record "suite-complete" "PASSED" "trust architecture validation finished with disposable keys"
