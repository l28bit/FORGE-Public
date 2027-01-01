# Security policy

## Scope

This repository is an independent engineering portfolio. It does not publish
production packages, operate a public package repository, or ship production
signing keys.

## Reporting

Report suspected vulnerabilities privately to the repository owner through
GitHub private vulnerability reporting after that free feature is enabled.

Do not open a public issue for credential exposure, signing-key material, or
an unpatched packaging defect that could affect downstream installers.

## What to include

- Affected revision or public-candidate identifier
- Reproduction steps on a disposable Linux environment
- Package format and distribution
- Whether the issue affects install, upgrade, rollback, or signature verification

## Controls

- Qualification signing keys are ephemeral and gitignored
- Production signing remains disabled
- Binary publication remains disabled
- GitHub Actions permissions default to `contents: read`
- Third-party Actions are pinned to full commit SHAs
- The release workflow refuses publication
- Public contributions must not receive private infrastructure access or privileged credentials

## Supported versions

The public candidate is a maintenance and disclosure tree derived from FORGE
`v1.0.0`. Security fixes are applied only to the public candidate or to a
later authorized maintenance revision. The original signed `v1.0.0` tag is
not rewritten.

## Out of scope

- Native ARM64 hardware qualification
- NVIDIA driver packaging or redistribution
- Distribution image CVEs already documented in
  `docs/security/SUPPLY-CHAIN-QUALIFICATION.md`
