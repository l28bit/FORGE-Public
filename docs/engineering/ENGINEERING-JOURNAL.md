# Engineering journal

Independent OPERATION FORGE work for NVIDIA requisition JR2020906. This is not NVIDIA employment work product.

## 2026-12-30 — Discovery

- Canonical remote `l28bit/FORGE` existed as a private repository with a single initial commit containing `README.md`.
- Local search found no prior RPM, DEB, Nix, repository, signing, or qualification implementation for this project.
- Unrelated trees using the word “Forge” were excluded.
- Decision: implement FORGE as a new standalone project on top of `origin/main`.

## 2026-12-30 — Reference application and packaging

- Implemented `forge-ref` with `version`, `validate`, `health`/`self-test`, and `show-config`.
- Added RPM spec and Debian packaging, including `%config(noreplace)` and a Debian conffile.
- Moved Python modules to `/usr/share/forge-ref/lib` after rpmlint reported `only-non-binary-in-usr-lib`.
- Built on Linux filesystems under `/var/tmp` because `/mnt/c` forces mode 0777.

## 2026-12-30 — Repositories, signing, and tests

- Published local RPM metadata with `createrepo_c` and APT metadata with `apt-ftparchive`.
- Generated an ephemeral qualification key. Private material remains gitignored.
- Signed RPM headers before writing checksums, because `rpm --addsign` mutates package bytes.
- Executed lifecycle, repository, rollback, container-matrix, and Nix checks on real package-manager state.

## 2026-12-30 — Defects found and corrected

- Windows CRLF broke shell execution; sources were normalized to LF.
- Parallel RPM and DEB rebuilds raced on `dist/sources`; later rebuilds were sequential.
- Debian helper treated `debian/docs` as executable on DrvFs; `build-deb.sh` now sets packaging file modes.
- Duplicate Debian conffile entries were removed with `override_dh_installdeb`.
- Nix `DESTDIR=$out PREFIX=$out` installed into `$out/$out`; the flake now uses `DESTDIR=$out PREFIX=`.
- Nix health failed `cli_present` until the checker accepted store binaries and `FORGE_REF_ROOT`.
- Container removal checks failed on bash command hashing; tests now run `hash -r`.
- GitHub Actions container jobs originally installed `git` after checkout; checkout now happens after `git` is installed.

## 2026-12-30 — Qualification posture

Local executable tests passed on Fedora 43 WSL, Podman Ubuntu 24.04, Debian 12, Rocky Linux 9, and Nix `x86_64-linux`. At requalification, the WSL guest named `local-wsl-guest` was Fedora 43, so DEB lifecycle and APT tests were re-executed in Ubuntu 24.04 containers.

## 2026-12-30 — Actions, vulnerability scan, and Nix ARM

- Confirmed HEAD `da63462aba4faf96bb48b2cf20205f05a64a254f` and successful Actions runs `52845754297` and `52845779810`.
- Recorded the Node.js 20 checkout warning. `actions/checkout` `v4.2.2` uses `node20`; pinned `v7.0.1` commit `3d3c42e5aac5ba805825da76410c181273ba90b1` uses `node24` and remains SHA-pinned.
- Ran OSV-Scanner 2.8.1 against OSV.dev for the locked Actions pins and nixpkgs revision. The scanned identifiers returned 0 known vulnerabilities. Coverage limitations are recorded in `qualification/results/vuln-scan.json`.
- Executed Nix `aarch64-linux` in a QEMU-backed container after `uname` reported `aarch64`. The successful build required sandboxing to be disabled under emulation.

## 2026-12-31 — Final closure re-verification

- Re-executed unit tests, RPM lifecycle, RPM repository, RPM rollback, checksum verification, detached-signature verification, and RPM header-signature verification on Fedora 43 WSL.
- Re-executed DEB lifecycle, APT repository, DEB rollback, and lintian in a Podman Ubuntu 24.04 `x86_64` container.
- Re-executed the four-distribution container matrix and Nix `x86_64-linux` flake check, build, and runtime health.
- Verified DNF install and upgrade with `gpgcheck=1` and `repo_gpgcheck=1` after importing the qualification public key.
- Confirmed retained local artifacts still match the recorded SHA-256 values. Binary packages remain gitignored under `dist/`.
- Classification remains CONDITIONALLY QUALIFIED because vulnerability coverage is limited, signing used a test key, lintian reported `initial-upload-closes-no-bugs`, production publication is disabled, and `aarch64-linux` was qualified under QEMU rather than native ARM64 hardware.
- GitHub Actions push run `53015657673` and pull-request run `53015664464` passed on commit `e2ac022`. Those runs used the `v7.0.1` checkout pin, and the Node.js 20 warning was absent.

## 2026-12-31 — OPERATION FORGE ASCENDANT

- Preserved the FINALITY baseline at `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0`.
- Independently reproduced qualification on the independent qualification host in `<independent-qualification-workspace>`, including containers and disposable KVM VMs for Fedora, Rocky Linux, Ubuntu, and Debian.
- Expanded supply-chain coverage with Syft, Grype, and OSV-Scanner. `forge-ref` artifacts returned 0 Grype matches. Qualification images reported distribution CVEs; those findings are documented and are not treated as a vulnerability-free claim.
- Added `SOURCE_DATE_EPOCH` controls. Unsigned source, RPM, SRPM, and DEB rebuilds matched.
- Documented the lintian `initial-upload-closes-no-bugs` warning without inventing a Debian bug number. Later lintian produced no findings.
- Expanded failure injection, disposable trust-architecture validation, and an optional reference kernel-module demonstration.
- Native ARM64 hardware remained unavailable. QEMU-backed `aarch64-linux` evidence was retained and native ARM64 was excluded from qualified scope.
- Exact-commit qualification of `066c58dd12bc77e66115d8895b3e5fe3b35aa945` passed on the independent qualification host. GitHub Actions push `53040756349` and pull-request `53040764045` succeeded on that commit.
- Pull-request review findings were resolved: signing now collects only existing artifact directories, RPM signing macros are passed per invocation, and malformed configuration interpolation is reported as a configuration error.
- Exact-commit qualification of `32f35823d6fdf0e2189f63443dba7f73c76e2d16` passed on the independent qualification host with 7/7 unit tests. GitHub Actions push `53042041052` and pull-request `53042047297` succeeded on that commit.
- Classification within the declared release scope: FULLY QUALIFIED. Production publication remains disabled.
- OPERATION FORGE SEAL verified that `32f3582` was not the pull-request head, reconciled qualification evidence, reproduced a clean checkout of `a205cdd`, and certified the declared scope. Major development stops pending release approval.
- OPERATION FORGE LEGACY merged pull request `#1`, verified that the main tree matched qualified source `25f8f2637fc817ff8c5a96bbc068edd5a54e896b`, created the private signed source tag `v1.0.0`, archived local qualification artifacts, and placed the project in maintenance mode. Binary publication remains disabled.
