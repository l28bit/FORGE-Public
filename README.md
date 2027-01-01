# FORGE

Independent Linux packaging and release-engineering portfolio by Christopher Jones.

FORGE builds, signs, publishes, installs, upgrades, and rolls back a small
reference application, `forge-ref`, so package-manager behavior can be
measured on real RPM, DEB, and Nix systems.

This repository is a sanitized public candidate derived from the private
engineering repository `l28bit/FORGE`. It is not NVIDIA employment work
product. NVIDIA does not sponsor or endorse FORGE.

## Engineering problems

FORGE demonstrates:

- Native RPM and DEB construction for a versioned CLI
- Source RPM generation and binary-versus-source artifact selection
- Local signed DNF/YUM and APT repositories
- Configuration preservation across upgrade
- Install, upgrade, downgrade, remove, and rollback against live package databases
- Detached signatures, signed repository metadata, and tampered-metadata rejection
- Unsigned rebuild comparison under a fixed `SOURCE_DATE_EPOCH`
- Independent container and disposable-VM qualification
- A Nix flake for `x86_64-linux` and QEMU-backed `aarch64-linux`

## Qualified scope

| Target | Architecture | Package format | Status |
|---|---|---|---|
| Fedora 43 | x86_64 | RPM / SRPM | Qualified |
| Rocky Linux 9 | x86_64 | RPM / SRPM | Qualified |
| Ubuntu 24.04 | x86_64 | DEB | Qualified |
| Debian 12 | x86_64 | DEB | Qualified |
| Nix `x86_64-linux` | x86_64 | flake | Qualified |
| Nix `aarch64-linux` | aarch64 under QEMU | flake | Qualified as QEMU-backed execution |
| Native ARM64 hardware | aarch64 | hardware | Not qualified |

## Reproduce the results

Clone this public repository, then build on a Linux filesystem. Windows-mounted
trees force mode `0777` and break package metadata.

```bash
git clone https://github.com/l28bit/FORGE-Public.git
cd FORGE-Public
```

Unit tests:

```bash
make check
```

RPM host, Fedora 43 or Rocky Linux 9:

```bash
./scripts/build-rpm.sh 1.0.0 1.1.0
bash tests/unit/test-rpm-artifact-select.sh
sudo ./tests/lifecycle/rpm-lifecycle.sh
sudo ./tests/fault/rollback.sh rpm
```

DEB host, Ubuntu 24.04 or Debian 12:

```bash
./scripts/build-deb.sh 1.0.0 1.1.0
sudo ./tests/lifecycle/deb-lifecycle.sh
sudo ./tests/fault/rollback.sh deb
```

Nix:

```bash
nix flake check --print-build-logs
nix build .#default
```

Local signed repositories and unsigned reproducibility:

```bash
./scripts/generate-test-keys.sh
FORGE_SIGN_REPO=1 ./scripts/build-rpm-repo.sh
FORGE_SIGN_REPO=1 ./scripts/build-apt-repo.sh
./scripts/reproducibility.sh
./scripts/demo.sh
```

See `docs/REPRODUCIBILITY.md`, `docs/DEMONSTRATION.md`, and
`docs/qualification/PUBLIC-MATRIX.md`.

## What the evidence demonstrates

Original `v1.0.0` qualification, retained privately and represented here as
sanitized public evidence, recorded:

- Four qualified x86_64 Linux distributions
- RPM, SRPM, DEB, and Nix packages
- Byte-identical unsigned rebuilds
- Signed local repository metadata
- Configuration preservation
- Upgrade and rollback
- Independent container and KVM qualification
- QEMU-backed ARM64 Nix execution
- Verified archive restoration of the original release tree

This public candidate is a modified source tree. Original `v1.0.0`
qualification is not transferred automatically. Public-candidate
qualification results are recorded in `docs/qualification/PUBLIC-CANDIDATE.md`
after independent execution against this exact tree.

Evidence under `qualification/` is a labeled public representation of the
original engineering records. Original logs remain private.

## Architecture

- Source implementation: Python 3 standard-library CLI in `src/`
- RPM and SRPM packaging: `packaging/rpm/forge-ref.spec`
- Debian packaging: `packaging/deb/debian/`
- Nix flake: `flake.nix`
- Repository metadata: `scripts/build-rpm-repo.sh`, `scripts/build-apt-repo.sh`
- Cryptographic verification: ephemeral qualification keys, signed metadata, tamper tests
- CI qualification: `.github/workflows/ci.yml`
- Independent validation: `qualification/independent/host/`

Installed layout:

| Path | Purpose |
|---|---|
| `/usr/bin/forge-ref` | CLI |
| `/usr/share/forge-ref/lib/forge_ref/` | Python package |
| `/etc/forge-ref/config.ini` | Configuration file |
| `/usr/share/man/man1/forge-ref.1*` | Manual page |

## Qualification boundaries

- Native ARM64 hardware is not qualified.
- Production signing is disabled.
- Binary publication is disabled.
- The reference kernel module is not an NVIDIA driver.
- Distribution image vulnerabilities remain documented.
- FORGE is an independent engineering portfolio.
- NVIDIA does not sponsor or endorse FORGE.

## Licensing

The currently declared application license is MIT. See `LICENSE`.

Apache License 2.0 is prepared as the proposed application license in
`LICENSE.Apache-2.0`, contingent on explicit approval. Previous MIT grants
are not revoked. See `NOTICE` and `LICENSE.MIT`.

The original reference kernel module under `demo/kmod/` is GPL-2.0-only.

## Documentation

| Document | Contents |
|---|---|
| `docs/ARCHITECTURE.md` | Components and trust model |
| `docs/PACKAGING.md` | RPM and DEB construction |
| `docs/REPOSITORIES.md` | Local signed repositories |
| `docs/NIX.md` | Flake qualification |
| `docs/REPRODUCIBILITY.md` | Unsigned rebuild procedure |
| `docs/DEMONSTRATION.md` | Repeatable demonstration |
| `docs/qualification/PUBLIC-MATRIX.md` | Public qualification matrix |
| `docs/MAINTENANCE-POLICY.md` | Maintenance policy |
| `SECURITY.md` | Vulnerability reporting |
| `CONTRIBUTING.md` | Contribution rules |
| `NOTICE` | License and attribution notices |
| `THIRD_PARTY_NOTICES.md` | External tool notices |
