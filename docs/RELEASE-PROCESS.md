# Release process

Publishing is disabled until explicit approval.

## Local assembly

1. Build source archives, RPMs, and DEBs for the versions under test.
2. Generate local RPM and APT repositories.
3. Create or reuse the ephemeral qualification key.
4. Sign RPM headers, then write `SHA256SUMS` and detached signatures.
5. Generate SBOM and provenance records.
6. Run lifecycle, repository, rollback, matrix, reproducibility, and Nix checks.

Entry points:

- `./scripts/qualify.sh` on a single Linux host
- `./scripts/demo.sh`
- `./scripts/sign-artifacts.sh`
- `./scripts/reproducibility.sh`
- `./scripts/trust-architecture-validate.sh`
- `./scripts/generate-sbom.sh`

## GitHub

- `.github/workflows/ci.yml` builds and tests; it does not publish.
- `.github/workflows/release.yml` is manual and exits non-zero to refuse publication.

Do not publish a GitHub Release, activate production signing, or change repository visibility without Christopher Jones's approval.

## Version tag

Private source tag: `v1.0.0`.  
Tag target: `aa76c7c6dbebfdedbd545bcad7e7e15be6d66528`.  
Qualified source revision: `25f8f2637fc817ff8c5a96bbc068edd5a54e896b`.

The tag is an annotated signed Git tag. It is not a public GitHub Release and it does not publish binary packages.

Release notes: `docs/RELEASE-NOTES.md`.  
SEAL certification: `docs/engineering/FORGE-SEAL.md`.  
LEGACY consolidation: `docs/engineering/FORGE-LEGACY.md`.

## Recorded artifact hashes

See `qualification/ARTIFACT-INVENTORY.md`. Binary artifacts remain in local gitignored storage.

## Trust

Qualification signing uses disposable test keys. Production signing is described in `docs/security/RELEASE-TRUST-ARCHITECTURE.md` and is not active.
