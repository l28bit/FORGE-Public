# Public qualification matrix

This matrix separates original private `v1.0.0` evidence from public-candidate
requalification. Original qualification is not transferred automatically.

## Original qualified scope

| Target | Architecture | Format | Original result |
|---|---|---|---|
| Fedora 43 | x86_64 | RPM / SRPM | PASSED |
| Rocky Linux 9 | x86_64 | RPM / SRPM | PASSED |
| Ubuntu 24.04 | x86_64 | DEB | PASSED |
| Debian 12 | x86_64 | DEB | PASSED |
| Nix `x86_64-linux` | x86_64 | flake | PASSED |
| Nix `aarch64-linux` | QEMU aarch64 | flake | PASSED as QEMU-backed execution |
| Native ARM64 hardware | aarch64 | hardware | BLOCKED / not qualified |

Original qualified source: `25f8f2637fc817ff8c5a96bbc068edd5a54e896b`  
Original signed tag target: `aa76c7c6dbebfdedbd545bcad7e7e15be6d66528`

## Public candidate

Public-candidate results are recorded in `docs/qualification/PUBLIC-CANDIDATE.md`
after execution against the exact sanitized tree. The publication-candidate
revision `4394dbe13a173fa92f6f7df1e3a7eb8ab04c2ac4` passed the mandatory
public gates. The final publication revision is requalified independently
and is not assigned those earlier hashes.

Required public-candidate checks:

- Unit tests
- RPM and SRPM builds
- DEB builds
- Nix checks and builds
- Package installation
- Configuration preservation
- Upgrade and downgrade
- Rollback
- Repository signature verification
- Tampered metadata rejection
- Unsigned reproducibility comparisons
- Secret scanning
- Licensing review

## Evidence labeling

Files under `qualification/independent/host/` are a sanitized public
representation of original independent-host records. Original unsanitized
logs remain private.
