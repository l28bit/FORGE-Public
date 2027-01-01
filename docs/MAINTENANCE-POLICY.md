# Maintenance policy

FORGE is in maintenance mode. Major feature development is closed.

## Allowed changes

- Verified defects
- Security remediation
- Dependency and CI compatibility maintenance
- Documentation corrections
- Qualification regressions

## Required after packaging or signing changes

1. Rebuild on a Linux filesystem.
2. Re-run unit tests and the affected lifecycle or rollback suite.
3. Re-run RPM artifact-selection regression after RPM output changes.
4. Re-compare unsigned rebuilds when reproducibility controls change.
5. Record the exact revision that was requalified.

## Release controls

The following remain blocked without explicit approval:

- Production signing
- Binary publication
- Creation of a public GitHub Release that publishes packages
- Movement of the original `v1.0.0` tag
- Application of a new license without established authority and approval

## Public contribution boundary

Public CI uses GitHub-hosted runners and `contents: read` permissions.
Contributors do not receive private archive access, independent-host access,
or privileged credentials.

## Known limits

- Native ARM64 hardware is outside the qualified scope
- CI container jobs currently use the tags `fedora:43` and `ubuntu:24.04`
- Qualification container images contain documented distribution CVEs
- The optional kernel-module demonstration is not an NVIDIA driver
