# Testing

Executable tests are authoritative. Skipped work is recorded as SKIPPED. Blocked work is recorded as BLOCKED.

## Unit tests

```bash
make check
```

Dependency-free runner: `tests/unit/run_unit_tests.py`  
Measured result on exact engineering commit `32f3582`: 7 passed, 0 failed, including the independent host run. The added test rejects malformed configuration interpolation as a configuration error.

RPM artifact selection is covered by `tests/unit/test-rpm-artifact-select.sh`. The selector uses RPM metadata (`SOURCEPACKAGE` and `SOURCERPM`) and does not depend on checkout pathnames. Regression paths include `src`, `source`, spaces, and nested directories.

## Lifecycle

| Suite | Host | Result |
|---|---|---|
| `tests/lifecycle/rpm-lifecycle.sh` | Fedora 43 and Rocky Linux 9 | PASSED |
| `tests/lifecycle/deb-lifecycle.sh` | Ubuntu 24.04 and Debian 12 | PASSED |
| `tests/lifecycle/rpm-repo.sh` | Fedora 43 | PASSED |
| `tests/lifecycle/dnf-gpgcheck.sh` | Fedora 43 | PASSED with `gpgcheck=1` and `repo_gpgcheck=1` |
| `tests/lifecycle/apt-repo.sh` | Ubuntu 24.04 | PASSED |
| `tests/fault/rollback.sh rpm` | Fedora 43 | PASSED |
| `tests/fault/rollback.sh deb` | Ubuntu 24.04 | PASSED |
| `tests/fault/expanded.sh rpm` | Fedora 43 container on the independent qualification host | PASSED, with documented RPM SKIPPED cases |
| `tests/fault/expanded.sh deb` | Ubuntu 24.04 container on the independent qualification host | PASSED |

Lifecycle coverage includes clean install, version/config/health, upgrade, config preservation, reinstall, downgrade, corrupt-package rejection, remove/purge, and unrelated-file preservation.

Expanded fault coverage includes invalid configuration, unavailable repositories, unsupported DEB architecture, insufficient disk on a disposable tmpfs, interrupted DEB unpack, and recovery to the previous package version.

RPM expanded tests record:

- `unsupported-architecture`: SKIPPED because `forge-ref` is `noarch`; DEB architecture rejection covers this class
- `interrupted-installation`: SKIPPED because RPM transactions are atomic; recovery uses version rollback

## Independent host qualification

Commit `0432c52` was rebuilt and tested on the independent qualification host in Podman containers and disposable KVM virtual machines for Fedora 43, Rocky Linux 9.9, Ubuntu 24.04.5, and Debian 12.

Evidence: `qualification/independent/host/`.

## Cross-distribution matrix

| Target | Package family | Result |
|---|---|---|
| Ubuntu 24.04 | DEB | PASSED |
| Debian 12 | DEB | PASSED |
| Fedora 43 | RPM | PASSED |
| Rocky Linux 9 | RPM | PASSED |
| Nix `x86_64-linux` | flake | PASSED |
| Nix `aarch64-linux` | QEMU-backed flake | PASSED |
| Native ARM64 hardware | hardware | BLOCKED; excluded from qualified scope |

## GitHub Actions

Commit `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0`:

- Push run `53016037402`: PASSED
- Pull-request run `53016043761`: PASSED

Exact engineering commit `32f35823d6fdf0e2189f63443dba7f73c76e2d16`:

- Push run `53042041052`: PASSED
- Pull-request run `53042047297`: PASSED
- the independent qualification host exact-commit suite: PASSED, with native ARM64 BLOCKED

SEAL documentation commit `7152618eccaaa643919e41b59f5180c46f782731`:

- Push run `53048035851`: PASSED
- Pull-request run `53048042112`: PASSED
- the independent qualification host exact-commit suite: PASSED, including Nix two-build store-path MATCH, with native ARM64 BLOCKED

## Demonstration

```bash
./scripts/demo.sh
```

The demonstration builds packages, publishes a local signed repository when the toolchain is present, and runs lifecycle tests when executed as root.
