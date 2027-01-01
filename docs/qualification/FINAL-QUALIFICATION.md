# Final qualification

Date: 2026-12-31  
Repository: `l28bit/FORGE`  
Branch: `dev/packaging-qualification`  
Pull request: `https://github.com/l28bit/FORGE/pull/1`  
Starting commit: `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0`  
Qualified engineering commit: `32f35823d6fdf0e2189f63443dba7f73c76e2d16`  
Starting classification: **CONDITIONALLY QUALIFIED**  
Final classification: **FULLY QUALIFIED WITHIN DECLARED SCOPE**

This record covers independently executed qualification and inspected GitHub Actions evidence. It does not claim production signing, native ARM64 hardware testing, NVIDIA driver qualification, or NVIDIA employment.

## Declared release scope

In scope:

- `forge-ref` 1.0.0 and 1.1.0
- RPM, DEB, and Nix packaging
- Local signed repositories
- Qualification signing with disposable test keys
- x86_64 distribution qualification on Fedora 43, Rocky Linux 9, Ubuntu 24.04, and Debian 12
- QEMU-backed aarch64 Nix qualification
- GitHub Actions with publication disabled

Out of scope unless later authorized:

- Production repository publication
- Production signing keys
- Native ARM64 hardware support
- Redistribution of proprietary NVIDIA driver binaries
- Public repository visibility

## Preserved FINALITY baseline

| Metric | Value |
|---|---|
| Qualification result rows | 67 PASSED |
| Named assertions excluding suite-complete markers | 60 |
| Unit tests | 6/6 |
| Detached signatures | 8/8 verified |
| Distributions | 4 |
| Package formats | RPM, DEB, Nix |
| Architectures | x86_64 and QEMU-emulated aarch64 |
| GitHub Actions on `0432c52` | push `53016037402` success; pull request `53016043761` success |

## Independent host qualification of `0432c52`

Host: Rocky Linux 9.9, x86_64, KVM, Podman 5.8.2. Capacity omitted from this public representation.  
Workspace: `<independent-qualification-workspace>`.

Container qualification PASSED: unit tests 6/6, RPM and DEB builds, 8/8 detached signatures, Rocky/Fedora RPM lifecycle, Ubuntu/Debian DEB lifecycle, RPM and APT repositories, rollback, lintian execution, rpmlint after key import, and Nix `x86_64-linux`.

Disposable VM lifecycle PASSED on Rocky Linux 9.9, Ubuntu 24.04.5, Fedora 43 Cloud, and Debian 12. Those VMs executed install, upgrade, downgrade, corrupt-package rejection, removal, and package-database integrity checks.

Evidence: `qualification/independent/host/results/host.jsonl` and `qualification/independent/host/results/host-vm.jsonl`.

Independent rebuilds produced new artifact bytes. FINALITY hashes remain the previously qualified local artifacts. See `qualification/ARTIFACT-INVENTORY.md`.

## ASCENDANT measurements

| Area | Result | Evidence |
|---|---|---|
| Unit tests on exact commit `32f3582` | 7/7 PASSED | `qualification/independent/host/exact-32f3582/logs/unit-tests.log` |
| Unsigned source archive reproducibility | MATCH `640c816409b96ff4215418e33e245967e0022d0ab64130ad7cb74b5be4737d4c` | `qualification/independent/host/exact-32f3582/results/reproducibility-rpm.json` |
| Unsigned RPM reproducibility | MATCH `dc20fa706fdbdd77ef514bc0e91de297cd2f9aa97a5a8a10402f14c2946bb615` | same |
| Unsigned SRPM reproducibility | MATCH `5dbaeb5aeb7fbbad13d304f3772ff72bfb3a9b56bd86edb93a7be29a4b11aba6` | same |
| Unsigned DEB reproducibility | MATCH `b57f94cfe42b7004abc594c7f470739e7b336139476ef15c59d67f39d5bef7f4` | `qualification/independent/host/exact-32f3582/results/reproducibility-deb.json` |
| lintian | no findings after documented override | `qualification/independent/host/exact-32f3582/logs/deb-build-lintian.log` |
| rpmlint | 0 errors, 0 warnings | `qualification/independent/host/exact-32f3582/logs/rpmlint.log` |
| DNF `gpgcheck=1` / `repo_gpgcheck=1` | PASSED | `qualification/independent/host/exact-32f3582/logs/fedora-suite.log` |
| APT signed repository | PASSED | `qualification/independent/host/exact-32f3582/logs/ubuntu-suite.log` |
| Expanded RPM faults | PASSED, with documented SKIPPED cases | same Fedora log |
| Expanded DEB faults | PASSED | same Ubuntu log |
| Signing isolation | PASSED; `~/.rpmmacros` preserved; signing succeeded without `dist/deb` | `qualification/independent/host/exact-32f3582/logs/sign-rpm-only.log` |
| Trust architecture | PASSED with disposable keys | `qualification/independent/host/exact-32f3582/logs/trust-architecture.log` |
| Optional reference kmod demo | PASSED in disposable Ubuntu VM | `qualification/independent/host/ascendant/logs/kmod-vm.log` |
| Native ARM64 | BLOCKED; excluded from qualified scope | `qualification/independent/host/exact-32f3582/host-arch.txt` |
| Supply-chain scan | completed; see supply-chain document | `docs/security/SUPPLY-CHAIN-QUALIFICATION.md` |

Signed RPM hashes differ from unsigned MATCH hashes because header signing mutates package bytes.

## Qualification matrix

| Distribution / target | Architecture | Format | Host | Result |
|---|---|---|---|---|
| Fedora 43 | x86_64 | RPM lifecycle, repo, rollback, VM | the independent qualification host Podman and KVM | PASSED |
| Rocky Linux 9 | x86_64 | RPM lifecycle, VM | the independent qualification host Podman and KVM | PASSED |
| Ubuntu 24.04 | x86_64 | DEB lifecycle, APT, rollback, lintian, VM | the independent qualification host Podman and KVM | PASSED |
| Debian 12 | x86_64 | DEB lifecycle, VM | the independent qualification host Podman and KVM | PASSED |
| Nix `x86_64-linux` | x86_64 | flake check/build/runtime | the independent qualification host `nixos/nix` container | PASSED |
| Nix `aarch64-linux` | aarch64 | flake check/build/runtime | QEMU-backed `nixos/nix` container | PASSED |
| Native ARM64 hardware | aarch64 | hardware | unavailable | BLOCKED / excluded |
| GitHub Actions `0432c52` | x86_64 | CI workflows | GitHub-hosted runners | PASSED |
| Exact-commit `32f3582` | x86_64 | full independent-host suite | the independent qualification host | PASSED, native ARM64 BLOCKED |
| GitHub Actions `32f3582` | x86_64 | CI workflows | GitHub-hosted runners | PASSED |

Exact-commit CI:

- Push: [53042041052](https://github.com/l28bit/FORGE/actions/runs/53042041052) — success
- Pull request: [53042047297](https://github.com/l28bit/FORGE/actions/runs/53042047297) — success

## Remaining limitations

| Item | Class | Status |
|---|---|---|
| Native ARM64 hardware | externally blocked | Excluded from qualified scope; QEMU evidence retained |
| Production signing and publication | intentionally excluded | Disabled pending explicit approval |
| Qualification container-image CVEs | documented environment findings | Not vendored into `forge-ref`; not a vulnerability-free claim |
| CI container floating tags | documented limitation | Actions themselves are SHA-pinned |
| Optional kmod kernel-upgrade and Secure Boot enrollment | optional | Not required for `forge-ref` release scope |

## Classification

**FULLY QUALIFIED WITHIN DECLARED SCOPE**. Mandatory in-scope requirements passed on the exact engineering commit `32f35823d6fdf0e2189f63443dba7f73c76e2d16`. Native ARM64, production signing, and publication remain outside that scope. SEAL certification is recorded in `docs/engineering/FORGE-SEAL.md`. `32f3582` was not the pull-request head at SEAL start; later signed commits recorded evidence and documentation. The qualified source revision released privately as `v1.0.0` is `25f8f2637fc817ff8c5a96bbc068edd5a54e896b`. LEGACY consolidation is recorded in `docs/engineering/FORGE-LEGACY.md`.

## Reproduction

```bash
make check
./scripts/demo.sh
./scripts/reproducibility.sh
```

Independent evidence is under `qualification/independent/host/`.
