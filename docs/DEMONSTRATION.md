# Public demonstration guide

This guide is for a reviewer who wants to execute FORGE without private
infrastructure.

## Prerequisites

- Linux x86_64 host or disposable VM
- `python3`, `make`
- For RPM: `rpmbuild`, `rpm`, and root or sudo for lifecycle tests
- For DEB: `dpkg-buildpackage` or the documented nodh fallback
- For repositories: `createrepo_c` or `apt-ftparchive`, plus GnuPG
- For Nix: a Nix installation with flakes enabled

Build from a Linux filesystem, not a Windows-mounted tree.

## Short path

```bash
make check
./scripts/demo.sh
```

`scripts/demo.sh` runs unit tests, then builds and, when the required tools
and privileges are present, installs, upgrades, verifies a local repository,
and rolls back.

## Packaging path

RPM:

```bash
./scripts/build-rpm.sh 1.0.0 1.1.0
bash tests/unit/test-rpm-artifact-select.sh
sudo ./tests/lifecycle/rpm-lifecycle.sh
```

DEB:

```bash
./scripts/build-deb.sh 1.0.0 1.1.0
sudo ./tests/lifecycle/deb-lifecycle.sh
```

## Trust path

```bash
./scripts/generate-test-keys.sh
FORGE_SIGN_REPO=1 ./scripts/build-rpm-repo.sh
sudo ./tests/lifecycle/dnf-gpgcheck.sh
```

Qualification keys are local test keys. They are not production release keys.
Delete gitignored `keys/` after the demonstration if the environment is
shared.

## What not to claim

- Native ARM64 hardware support
- Production signing
- Published binary repositories
- NVIDIA driver installation or qualification
