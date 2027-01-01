# NVIDIA portfolio

Independent engineering portfolio aligned with NVIDIA requisition **JR2020906**, Software Linux Engineer – Installation and Packaging.

This is not NVIDIA employment work product.

## Role alignment

The work demonstrates packaging engineering:

- Native RPM and DEB construction for a versioned CLI
- Repository publication for DNF/YUM and APT
- Configuration-file upgrade semantics
- Install, upgrade, downgrade, remove, and rollback against live package databases
- Cross-distribution verification on Fedora, Rocky Linux, Ubuntu, and Debian
- Independent rebuild and disposable-VM qualification on the independent qualification host
- Nix packaging on `x86_64-linux` and QEMU-backed `aarch64-linux`
- Checksums, signatures, SBOM, supply-chain scanning, and a disabled publication path
- Optional kernel-module packaging demonstration using an original reference module

## What a reviewer can execute

1. `make check`
2. `./scripts/demo.sh`
3. `./scripts/build-rpm.sh 1.0.0 1.1.0` on Fedora
4. `./scripts/build-deb.sh 1.0.0 1.1.0` on Ubuntu or Debian
5. Lifecycle and repository tests under `tests/`
6. `nix flake check` and `nix build .#default`
7. Inspection of `qualification/independent/host/` and `docs/qualification/PUBLIC-MATRIX.md`

## Evidence standard

Claims in this repository are limited to executed tests. Skipped infrastructure is labeled SKIPPED. Blocked infrastructure is labeled BLOCKED. Native ARM64 hardware support is not claimed. NVIDIA driver qualification is not claimed.

This is an independent engineering portfolio. NVIDIA does not sponsor or endorse FORGE.

## Current qualification

Original `v1.0.0` qualification remains recorded in `docs/qualification/FINAL-QUALIFICATION.md` and `docs/engineering/ASCENDANT-CLOSURE.md`. That original qualification is not transferred automatically to this modified public candidate. Public-candidate results are recorded in `docs/qualification/PUBLIC-CANDIDATE.md`. Native ARM64 hardware support is not claimed. NVIDIA driver qualification is not claimed.
