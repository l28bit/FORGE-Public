# Maintenance and handover

Independent OPERATION FORGE portfolio. Maintainer: Christopher Jones.

OPERATION FORGE LEGACY released `v1.0.0` privately as a signed source tag. Major development is closed. Maintenance mode is active.

## What must keep working

- `make check`
- RPM and DEB builds for 1.0.0 and 1.1.0
- Local signed RPM and APT repositories
- Lifecycle, repository, rollback, and expanded fault tests
- Nix flake check and build on `x86_64-linux`
- GitHub Actions with publication disabled

## Allowed future work

- Verified defects
- Security remediation
- Dependency maintenance
- CI compatibility
- Documentation corrections
- Qualification regressions
- Explicitly authorized enhancements

## Routine maintenance

1. Rebuild packages on a Linux filesystem, not a Windows-mounted tree.
2. Keep `SOURCE_DATE_EPOCH` stable when comparing unsigned artifacts.
3. Re-run lintian on Ubuntu or Debian and rpmlint on Fedora after packaging changes.
4. Re-run Grype or an equivalent scanner after dependency or image changes. Record scanner versions and database timestamps.
5. Rotate qualification keys by deleting gitignored `keys/` and regenerating. Never commit private keys.
6. Keep GitHub Actions pinned to full commit SHAs.
7. Re-qualify after packaging, signing, or repository changes.

## Independent rebuild

Independent-host workspace used during ASCENDANT: `<independent-qualification-workspace>`.

Do not modify independent-host storage pools, production services, GPU drivers, boot configuration, or host networking without explicit authorization.

## Artifact restoration

Binary packages are gitignored. Restore them with the commands in `qualification/ARTIFACT-INVENTORY.md`. Signed RPM hashes change when the signing key changes.

Local LEGACY archive: `<local-archive-root>\v1.0.0\`  
Independent-host copy: `<independent-qualification-workspace>/legacy-archive-v1.0.0/`

## Release controls

The private source tag `v1.0.0` exists. The following remain blocked without explicit approval:

- package publication
- production signing
- repository visibility change
- creation of a public GitHub Release

## Known maintenance limits

- Native ARM64 hardware is not in the qualified scope
- CI container jobs use floating tags `fedora:43` and `ubuntu:24.04`
- Qualification container images contain distribution CVEs documented in `docs/security/SUPPLY-CHAIN-QUALIFICATION.md`
- The optional kernel-module demonstration is not part of `forge-ref` maintenance unless that path is intentionally revived
- After LEGACY, change packaging, signing, or qualification behavior only to correct a verified defect
- Re-qualify the exact resulting commit after any such correction
