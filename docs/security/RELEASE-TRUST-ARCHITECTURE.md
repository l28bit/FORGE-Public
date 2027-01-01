# Release trust architecture

Date: 2026-12-31

Qualification signing and production signing are separate. Production signing remains disabled until Christopher Jones explicitly authorizes it. This document describes a production-capable process and records validation with disposable test keys only.

## Current qualification identity

Independent host rebuild of `0432c52`:

```
FORGE Qualification Test Key <forge-qualification@localhost>
Fingerprint: 43B7 AA64 4BC3 3E8A 942A  27C6 76EF 0F8F 97BE 49E0
```

ASCENDANT rebuild on the independent qualification host:

```
FORGE Qualification Test Key <forge-qualification@localhost>
Fingerprint: 2978 4449 FD7A F142 A8BC  565B 5633 53A6 CB20 05BF
```

FINALITY local qualification used fingerprint `BF10 B7B5 2506 5D8A FA20  CD6D C209 21DB F437 A61C`.

These keys are ephemeral, gitignored, and unsuitable for production.

## Production-capable process

1. **Identity management.** Generate a dedicated production key on an offline or otherwise controlled signing host. Record the fingerprint, creation date, expiry, and custodian. Do not reuse qualification keys.
2. **Public-key distribution.** Publish only the armored public key and fingerprint through the repository documentation and the signed repository metadata path. Clients import that public key before enabling signature checks.
3. **Scoped repository trust.** RPM clients use `gpgcheck=1` and `repo_gpgcheck=1`. APT clients use a signed `InRelease` and a dedicated `signed-by` keyring. A repository signed by any other key must fail closed.
4. **Expiration and rotation.** Production keys should expire. Rotation publishes the new public key, re-signs current metadata, and retains the previous public key until clients have updated.
5. **Revocation.** Generate a revocation certificate at key creation, store it separately from the private key, and import it if the private key is compromised or retired.
6. **Artifact verification.** Verify detached signatures, RPM header signatures, and repository metadata before install. Reject tampered metadata.
7. **Secret handling.** Private keys stay out of Git, CI logs, and chat. CI publication jobs remain disabled. Qualification private keys live under gitignored `keys/` and `/var/tmp`.
8. **Separation.** Qualification keys sign local test repositories. Production keys, if later authorized, sign only the approved release artifacts and published repository metadata.

## Validation with disposable keys

`./scripts/trust-architecture-validate.sh` was executed on the independent qualification host on 2026-12-31.

| Check | Result |
|---|---|
| Disposable 7-day key generation | PASSED |
| Detached artifact signature verification | PASSED |
| Client verification with exported public key | PASSED |
| Verification without the signing public key | PASSED, failed closed |
| Revocation certificate import | PASSED |
| Release workflow still refuses publication | PASSED |

Evidence: `qualification/independent/host/ascendant/logs/trust-architecture.log` and `qualification/independent/host/ascendant/results/trust-architecture.jsonl`.

GnuPG wrote the revocation certificate at key creation with a colon-prefixed armor header. The validation script strips that colon before import. After revocation import, GnuPG policy may still report a mathematically valid signature; operators must treat a revoked key as untrusted regardless of that residual verification result.

## Disabled production path

`.github/workflows/release.yml` is manual and exits non-zero with `Release publishing is disabled.` No production private key was generated, transferred, or committed during ASCENDANT.

## Operator rules

- Do not enable production signing without explicit approval.
- Do not commit `keys/`, `*.rev` private material, or exported secret keys.
- Do not describe qualification signatures as a production trust root.
