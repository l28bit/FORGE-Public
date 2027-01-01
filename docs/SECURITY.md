# Security

## Controls implemented

- Ephemeral qualification signing key; private material is gitignored
- Detached GnuPG signatures for RPMs, DEBs, source archives, and `SHA256SUMS`
- RPM header signatures via `rpmsign --addsign` or `rpm --addsign`, with signing macros passed per invocation so an existing `~/.rpmmacros` is preserved
- Signed RPM repository metadata and APT `InRelease`
- DNF client verification with `gpgcheck=1` and `repo_gpgcheck=1`
- Tampered metadata rejection tests
- Untrusted APT repository rejection test
- Shell scripts require `set -euo pipefail`
- Runtime application uses the Python standard library only
- GitHub Actions permissions default to `contents: read`
- Release workflow refuses publication
- Production signing remains disabled

## Measured scans

Independent host supply-chain qualification on 2026-12-31:

- Syft 1.58.0 generated SPDX and CycloneDX inventories
- Grype 0.124.0, DB `v6.1.11` built `2026-12-31T06:20:45Z`, reported 0 matches for `forge-ref` source, RPM, and DEB
- OSV-Scanner 2.8.1 native source scan found no supported lockfiles
- Qualification container images reported multiple distribution CVEs; those findings are recorded in `docs/security/SUPPLY-CHAIN-QUALIFICATION.md`

A zero-finding result for `forge-ref` artifacts is not a claim that FORGE or its build environments are vulnerability-free.

FINALITY OSV coverage of seven Git and GitHub Actions identifiers remains recorded in `qualification/results/vuln-scan.json`.

## Packaging quality

- rpmlint on ASCENDANT binary RPMs: 0 errors, 0 warnings
- lintian on Ubuntu 24.04 after the documented override: no findings
- The earlier `initial-upload-closes-no-bugs` warning was investigated and documented without inventing a Debian bug number

## Key identity

Qualification keys are local test keys. Current recorded fingerprints are listed in `docs/security/RELEASE-TRUST-ARCHITECTURE.md`. They are not production release keys.

## Secret handling

Tracked-file review found script references to gitignored `keys/forge-test-private.asc`. No private key material is tracked. Production private keys were not generated.
