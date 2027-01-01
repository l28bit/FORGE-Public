# Local package repositories

Production repositories are not published. Qualification uses local signed repositories and ephemeral test keys.

## RPM repository

```bash
FORGE_SIGN_REPO=1 ./scripts/build-rpm-repo.sh
```

- Publisher: `createrepo_c` (constrained Python fallback exists if `createrepo_c` is absent)
- Output: `repos/rpm/`
- Signed metadata: `repodata/repomd.xml.asc`
- Client tests: `tests/lifecycle/rpm-repo.sh` and `tests/lifecycle/dnf-gpgcheck.sh`

ASCENDANT Fedora 43 container results on the independent qualification host:

- DNF install of 1.0.0 with `gpgcheck=1` and `repo_gpgcheck=1`: PASSED
- DNF upgrade to 1.1.0 with `gpgcheck=1` and `repo_gpgcheck=1`: PASSED
- `repomd.xml` signature verification: PASSED
- Tampered metadata signature rejection: PASSED

Evidence: `qualification/independent/host/ascendant/logs/fedora-repo-fault.log`.

Independent host qualification of `0432c52` also passed local RPM repository install and upgrade. Evidence: `qualification/independent/host/logs/fedora-rpm-repo.log`.

## APT repository

```bash
FORGE_SIGN_REPO=1 ./scripts/build-apt-repo.sh
```

- Publisher: `apt-ftparchive`
- Output: `repos/apt/`
- Signed metadata: `dists/stable/InRelease` and `Release.gpg`
- Client test: `tests/lifecycle/apt-repo.sh`

ASCENDANT Ubuntu 24.04 container results on the independent qualification host:

- APT install of 1.0.0-1: PASSED
- APT upgrade to 1.1.0-1: PASSED
- InRelease verification: PASSED
- Tampered InRelease rejection: PASSED
- Untrusted repository rejection: PASSED

Evidence: `qualification/independent/host/ascendant/logs/ubuntu-repo-fault.log`.

## Trust boundary

Clients must import the qualification public key before enabling signature checks. A missing or wrong key must fail closed. Production repository trust is described in `docs/security/RELEASE-TRUST-ARCHITECTURE.md` and remains disabled.
