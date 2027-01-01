# OPERATION FORGE SEAL

Date: 2026-12-31  
Mission owner: Christopher Jones  
Repository: `https://github.com/l28bit/FORGE`  
Branch: `dev/packaging-qualification`  
Pull request: `https://github.com/l28bit/FORGE/pull/1`  
Visibility: PRIVATE

This is an independent engineering portfolio. It is not NVIDIA employment work product.

## Commit identity at SEAL start

| Item | SHA |
|---|---|
| FINALITY / ASCENDANT starting commit | `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0` |
| Latest ASCENDANT qualified engineering commit | `32f35823d6fdf0e2189f63443dba7f73c76e2d16` |
| PR `#1` head at SEAL start | `a205cdd1bcac3c29c1e105c265e20cec5856e5a9` |

`32f3582` is **not** the current pull-request head. Two later signed documentation commits recorded exact-commit evidence:

- `d971ee90a7b743140076d2c6d9db7cba55a92d5b`
- `a205cdd1bcac3c29c1e105c265e20cec5856e5a9`

Those later commits changed documentation and evidence only. They did not change `src/`, packaging metadata, or qualification scripts. `README.md` is included in the source archive, so unsigned source and package hashes for `a205cdd` differ from `32f3582`.

The SEAL documentation commit is `7152618eccaaa643919e41b59f5180c46f782731`. That exact revision was requalified on the independent qualification host.

## Final qualification classification

**FULLY QUALIFIED WITHIN DECLARED SCOPE**

Every mandatory requirement in the declared scope passed on the independently requalified engineering commit `32f35823d6fdf0e2189f63443dba7f73c76e2d16`. Scope exclusions below were not removed to obtain the classification.

If the SEAL documentation commit changes the source revision, that exact revision is requalified before this classification is treated as applying to the pull-request head.

## Declared release scope

Qualified:

- Linux x86_64 environments: Fedora 43, Rocky Linux 9, Ubuntu 24.04, Debian 12
- Package formats: RPM, DEB, and Nix
- QEMU-qualified `aarch64` Nix execution
- Qualification signing with disposable test keys
- Local signed repositories
- GitHub Actions with publication disabled

Excluded pending later authorization or hardware:

- Native ARM64 hardware qualification
- Production signing
- Package publication
- Merge of pull request `#1`
- Tag `v1.0.0`
- Public repository visibility
- NVIDIA driver qualification and redistribution of proprietary NVIDIA material

## Engineering history

1. Discovery found a private repository with only an initial README. FORGE was implemented as a new packaging qualification project.
2. `forge-ref` was packaged as RPM and DEB, with `%config(noreplace)` and Debian conffiles.
3. Local `createrepo_c` and `apt-ftparchive` repositories, ephemeral signing, lifecycle tests, rollback, and Nix flake checks were added.
4. FINALITY closed at `0432c52` as CONDITIONALLY QUALIFIED: 67 passing result rows, 60 named assertions, 6/6 unit tests, 8/8 detached signatures, four distributions, RPM/DEB/Nix, x86_64 plus QEMU aarch64.
5. ASCENDANT independently reproduced qualification on the independent qualification host, expanded supply-chain coverage, added unsigned reproducibility controls, expanded failure injection, documented production-capable trust architecture with disposable keys, and completed an optional reference kernel-module demonstration.
6. Pull-request review findings for signing isolation and configuration errors were fixed in `32f3582`. That commit passed exact-commit qualification on the independent qualification host with 7/7 unit tests.
7. SEAL reconciles that evidence, certifies the declared scope, and moves the project to maintenance mode pending release approval.

## ASCENDANT objective reconciliation

| Objective | Result | Evidence |
|---|---|---|
| Baseline preservation | completed | `docs/engineering/ASCENDANT-BASELINE.md` |
| Independent host qualification | PASSED for `0432c52` containers and disposable VMs | `qualification/independent/host/results/` |
| Supply-chain inventory and scanning | completed; environment CVEs remain | `docs/security/SUPPLY-CHAIN-QUALIFICATION.md` |
| Packaging quality | lintian no findings after documented override; rpmlint 0 errors, 0 warnings | exact-commit logs |
| Unsigned reproducibility | RPM, SRPM, DEB, and source MATCH | exact-commit reproducibility JSON |
| Optional GPU kernel packaging demonstration | PASSED with original reference module | `docs/engineering/GPU-KERNEL-PACKAGING.md` |
| ARM64 closure | QEMU aarch64 retained; native ARM64 BLOCKED and excluded | `qualification/logs/nix-aarch64.log` |
| Trust architecture | PASSED with disposable keys; production signing disabled | `docs/security/RELEASE-TRUST-ARCHITECTURE.md` |
| Failure injection | PASSED in disposable environments, with documented RPM SKIPPED cases | exact-commit Fedora and Ubuntu suite logs |
| Repository consolidation and artifact inventory | completed | `qualification/ARTIFACT-INVENTORY.md` |
| Portfolio documentation | completed | `README.md` and `docs/` |
| Exact-commit qualification | PASSED for `32f3582` | `qualification/independent/host/exact-32f3582/` |
| Review findings | resolved in `32f3582` | signing isolation and config-error tests |

No ASCENDANT objective remains unimplemented inside the declared scope. Native ARM64, production signing, and publication remain excluded.

## Consolidated qualification matrix

Repeated executions of the same test are not counted as additional unique coverage.

| Unique requirement | FINALITY | ASCENDANT / independent host | SEAL clean checkout of `a205cdd` |
|---|---|---|---|
| Unit tests | 6/6 PASSED | 7/7 PASSED on `32f3582` | 7/7 PASSED |
| Fedora 43 RPM lifecycle | PASSED | PASSED, including disposable VM | not re-run locally |
| Rocky Linux 9 RPM lifecycle | PASSED | PASSED, including disposable VM | not re-run locally |
| Ubuntu 24.04 DEB lifecycle | PASSED | PASSED, including disposable VM | DEB build and lintian PASSED |
| Debian 12 DEB lifecycle | PASSED | PASSED, including disposable VM | not re-run locally |
| RPM repository install/upgrade and metadata signature | PASSED | PASSED with `gpgcheck=1` and `repo_gpgcheck=1` | not re-run locally |
| APT repository install/upgrade and `InRelease` | PASSED | PASSED | not re-run locally |
| Configuration preservation | PASSED | PASSED | covered by earlier suites |
| Rollback and corrupt-package rejection | PASSED | PASSED | covered by earlier suites |
| Expanded failure injection | partial | PASSED, with documented RPM SKIPPED cases | covered by earlier suites |
| Detached signatures | 8/8 | 9 including `SHA256SUMS` on exact-commit run | not re-signed locally |
| lintian | warning investigated | no findings after documented override | executed; no errors |
| rpmlint | 0 errors, 0 warnings | 0 errors, 0 warnings | not re-run locally |
| Nix `x86_64-linux` flake check/build/runtime | PASSED | PASSED | not re-run locally |
| Nix `aarch64-linux` under QEMU | PASSED | retained; not native hardware | not re-run locally |
| Unsigned RPM/DEB/source reproducibility | not claimed | MATCH | MATCH on clean checkout |
| Nix byte-identical rebuild | not measured | not measured | two-build store path MATCH on `7152618` |
| Trust architecture with disposable keys | not in FINALITY | PASSED | not re-run locally |
| Optional reference kmod demonstration | not in FINALITY | PASSED | optional; not re-run |
| GitHub Actions | PASSED on `0432c52` | PASSED on `32f3582` and `a205cdd` | CI is the clean GitHub checkout |

FINALITY 67/60 metrics remain the original local qualification count. Independent host rows reproduce those behaviors; they are not added to 67.

## Supported platform matrix

| Platform | Architecture | Format | Qualification | Status |
|---|---|---|---|---|
| Fedora 43 | x86_64 | RPM | native containers, CI, disposable VM | QUALIFIED |
| Rocky Linux 9 | x86_64 | RPM | native containers, disposable VM | QUALIFIED |
| Ubuntu 24.04 | x86_64 | DEB | native containers, CI, disposable VM | QUALIFIED |
| Debian 12 | x86_64 | DEB | native containers, disposable VM | QUALIFIED |
| NixOS / Nix | x86_64 | flake | `nixos/nix` container and CI | QUALIFIED |
| NixOS / Nix | aarch64 | flake | QEMU user-mode emulation | QEMU-QUALIFIED |
| Native ARM64 hardware | aarch64 | any | unavailable | EXCLUDED |
| Production repositories | any | any | publication disabled | EXCLUDED |

## Reproducibility measurements

Unsigned rebuild comparison is the byte-identical test. Two independent builds of the same revision, same host class, and `SOURCE_DATE_EPOCH=1700000000` must produce the same SHA-256.

### RPM

Exact-commit independent-host qualification of `32f3582`:

```
dc20fa706fdbdd77ef514bc0e91de297cd2f9aa97a5a8a10402f14c2946bb615  unsigned RPM 1.0.0 MATCH
5dbaeb5aeb7fbbad13d304f3772ff72bfb3a9b56bd86edb93a7be29a4b11aba6  unsigned SRPM 1.0.0 MATCH
```

SEAL clean checkout of `a205cdd` on Fedora 43 WSL:

```
db7eaaa6aaae1fb708d8e27f92928fdc400ee2a89847a25da3e11a7e3a9c40fb  unsigned RPM 1.0.0 MATCH
88283f88fb822fda58e9918aa73b59c8f005487ef349bf4160789d11c9a89552  unsigned SRPM 1.0.0 MATCH
```

These RPM hashes are byte-identical across two builds of the same revision on the same host. They are not expected to match across `32f3582` and `a205cdd`, because `README.md` is part of the source archive. Signed RPM hashes are different again because header signing mutates package bytes.

### DEB

Exact-commit independent-host qualification of `32f3582`:

```
b57f94cfe42b7004abc594c7f470739e7b336139476ef15c59d67f39d5bef7f4  DEB 1.0.0 MATCH
```

SEAL clean checkout of `a205cdd` in Ubuntu 24.04:

```
de81e67b1ba460d982d72aed3aa7b624bf2e60eba847b7576b3dc2254a01d41a  DEB 1.0.0 MATCH
```

DEB signing in this workflow is detached, so a signed DEB hash can match the unsigned DEB hash. Cross-revision DEB hashes differ when `README.md` changes.

### Source archives

```
32f3582 the independent qualification host: 640c816409b96ff4215418e33e245967e0022d0ab64130ad7cb74b5be4737d4c  MATCH
a205cdd clean checkout: 833e090d9fbca632cbc54db14bbf8eeefdef919b305a0b0673b61e6374ec2a2f  MATCH
```

The clean-checkout source hash matched on both the Fedora WSL RPM host and the Ubuntu DEB container.

### Nix

Nix qualification evidence is functional, not previously a byte-identical rebuild claim:

- `nix flake check` PASSED
- `nix build .#default` PASSED
- runtime `version`, `validate`, and `health` PASSED
- `x86_64-linux` store path observed on `32f3582`: `/nix/store/mvabap4x725nr0ip51fs8qg6fb47pc4l-forge-ref-1.0.0`
- runtime closure listing: 23 store paths
- `aarch64-linux` PASSED under QEMU with `sandbox = false`

The flake uses `src = self`, so the Nix output path depends on the full tree, including documentation. A store path recorded in this file cannot be the store path of the commit that contains the recorded path. SEAL therefore treats Nix reproducibility as: two builds of the same revision must produce the same store path. That comparison is recorded after the final revision is frozen.

Nix functional success is not the same evidence as RPM/DEB byte-identical SHA-256 matches.

SEAL requalification of `7152618` built the flake twice. Both builds produced the same store path:

```
/nix/store/zgcmk8i74xiixwjsgqxqkrz8g47fzzmm-forge-ref-1.0.0
```

That is byte-identical Nix output-path evidence for that exact revision. It is not an RPM/DEB SHA-256 comparison, and it is not native ARM64 hardware evidence.

SEAL unsigned MATCH hashes for `7152618` on the independent qualification host:

```
d110bc923d530c2246b52bbd50c5b0b70a5cb6453d54290ecb1a27f9a2befd59  source archive 1.0.0 MATCH
d9d4d58a4a5a9489675be1f1a7458a9f7f2ad0b40dab54cd93b290c30635b94f  unsigned RPM 1.0.0 MATCH
76163861e04a60d80a9b4996aef694901653de42faa94570df9d288b03ecc009  unsigned SRPM 1.0.0 MATCH
031b5ac7c83206e06850af7e39afd25247ee65e5eb085edd268fc64d11e7d6c5  DEB 1.0.0 MATCH
```

## CI evidence

Required workflow: `forge-ci` (`.github/workflows/ci.yml`).  
Publication workflow `forge-release` is manual and refuses publication.

| Revision | Push | Pull request | Result |
|---|---|---|---|
| `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0` | `53016037402` | `53016043761` | success |
| `32f35823d6fdf0e2189f63443dba7f73c76e2d16` | `53042041052` | `53042047297` | success |
| `a205cdd1bcac3c29c1e105c265e20cec5856e5a9` | `53042908878` | `53042913612` | success |
| `7152618eccaaa643919e41b59f5180c46f782731` | `53048035851` | `53048042112` | success |

Jobs on `a205cdd`: static-analysis, rpm-build, deb-build, and nix succeeded. release-assembly succeeded on push and was skipped on pull_request, which is the intended publication-disabled behavior.

## Independent host results

Host: Rocky Linux 9.9, x86_64, KVM, Podman 5.8.2. Capacity omitted from this public representation.  
Workspace: `<independent-qualification-workspace>`.

- Independent rebuild of `0432c52` PASSED in containers and disposable VMs for Fedora, Rocky Linux, Ubuntu, and Debian
- Exact-commit qualification of `32f3582` PASSED: 21 PASSED, 1 BLOCKED native ARM64, 0 FAILED
- SEAL exact-commit qualification of `7152618` PASSED: 21 PASSED, 1 BLOCKED native ARM64, 0 FAILED
- Native ARM64 remains BLOCKED because the independent qualification host is x86_64

## Security findings

Supply-chain scan host: the independent qualification host.  
Scanned tree: independent clone of `0432c52`.  
Tools: Syft 1.58.0, Grype 0.124.0, OSV-Scanner 2.8.1.  
Grype DB: `v6.1.11`, built `2026-12-31T06:20:45Z`.

| Target | Result |
|---|---|
| `forge-ref` source, RPM, DEB | Grype 0 matches |
| Source tree | OSV native scan found no supported lockfiles |
| Direct application dependencies | Python standard library only |
| Runtime dependency | `python3 >= 3.9` |
| Nix runtime closure | 23 store paths |
| GitHub Actions | checkout and install-nix-action pinned to full SHAs |

Qualification container images reported distribution CVEs, including Debian Critical `perl-base` and `libc` findings without reported fixes at scan time, and a Critical `libssh2` finding in `nixos/nix:latest`. Those findings belong to disposable build and test images. They are not vendored into `forge-ref`.

A zero-finding result for `forge-ref` artifacts is not a vulnerability-free claim. The supply-chain scan was executed against `0432c52`. Later commits changed application configuration handling and documentation, not third-party dependencies.

Tracked-file review found no private keys, tokens, or committed RPM/DEB/source packages. Scripts refer to gitignored `keys/forge-test-private.asc`.

## Local artifact integrity

Retained FINALITY artifacts on the original workstation matched `qualification/results/SHA256SUMS`:

```
add2c8c0885c51e3b198b7d174127e4c187876cc472f654c6c60e69efa31b113  forge-ref_1.0.0-1_all.deb
adab342f2199398b2526cad6373bd240113df60753cc722a679aa912879c12eb  forge-ref_1.1.0-1_all.deb
1c34a010adac148d7176dc30d4cff7327678ceefde2ad84ddd105897d140bb37  forge-ref-1.0.0-1.noarch.rpm
f7573fccc0b923810ff056c751910df007d75118884f8a95714b12df066201db  forge-ref-1.0.0-1.src.rpm
948db0a2b8d8ed6e156c119515dbd89bbdf366d49418b15019f8592c5e7932c8  forge-ref-1.1.0-1.noarch.rpm
8576d2294477b8476fc22895661a9d57ff6a0cf87cb469cbedc737ec81993a3a  forge-ref-1.1.0-1.src.rpm
64141c93a3f89fdec51d395bd7f09b7e23af9e48419cc8d3fb7da69b2b076285  forge-ref-1.0.0.tar.gz
dc60e65f4e3ebdd208fd335ed5715f634ac850d86ab5001ee852a7efd92e3a53  forge-ref-1.1.0.tar.gz
```

Independent rebuilds produce different signed bytes. Restoration instructions are in `qualification/ARTIFACT-INVENTORY.md`.

## Clean checkout

A clean clone of `a205cdd1bcac3c29c1e105c265e20cec5856e5a9` reproduced:

- `make check`: 7/7
- RPM build and unsigned RPM/SRPM/source MATCH
- DEB build, lintian execution, and unsigned DEB/source MATCH

## Remaining limitations

- Native ARM64 hardware was unavailable. QEMU aarch64 evidence is not native hardware qualification.
- Production signing and publication remain disabled.
- Qualification container images contain distribution CVEs.
- CI container jobs use floating tags `fedora:43` and `ubuntu:24.04`.
- Nix `aarch64-linux` required sandboxing to be disabled under QEMU.
- Nix byte-identical rebuilds were not part of the original ASCENDANT claim; SEAL measures them separately.
- The optional kernel-module demonstration used an original reference module, not an NVIDIA driver, and did not perform a live kernel upgrade or Secure Boot enrollment.
- RPM expanded tests skip architecture rejection because `forge-ref` is `noarch`, and skip interrupted RPM transactions because RPM transactions are atomic.
- Supply-chain scanning was recorded against `0432c52`, not re-executed as a full image rescan during SEAL.

## Pull-request review

PR `#1` remains OPEN and MERGEABLE. Review findings for signing isolation and configuration errors were fixed in `32f3582`. No tracked secrets or unintended binary packages were found. Publication remains disabled.

## Release approval checklist

- [x] Verify `32f3582` full SHA and compare it with the current PR head
- [x] Reconcile ASCENDANT objectives against evidence
- [x] Consolidated qualification matrix without double-counting
- [x] RPM, DEB, and Nix reproducibility recorded separately
- [x] GitHub Actions passed on `32f3582`, SEAL-start HEAD `a205cdd`, and SEAL documentation commit `7152618`
- [x] Exact-commit requalification of `7152618` on the independent qualification host
- [x] Security findings and SBOM coverage reviewed
- [x] Declared release scope recorded
- [x] Local artifact integrity verified
- [x] README, release notes, maintenance guide, interview guide, and résumé accomplishments updated
- [x] Clean checkout reproduced documented unit, RPM, and DEB qualification steps
- [x] Merge pull request `#1` — completed in OPERATION FORGE LEGACY
- [x] Create tag `v1.0.0` — completed in OPERATION FORGE LEGACY as a private signed source tag
- [ ] Publish packages — requires explicit approval
- [ ] Activate production signing — requires explicit approval
- [ ] Change repository visibility — requires explicit approval

## Recommendation

**APPROVE** release of the private, unpublished qualification portfolio within the declared scope.

LEGACY later merged pull request `#1` and created the private source tag `v1.0.0` after explicit approval. Do not publish packages, enable production signing, or make the repository public without Christopher Jones's explicit approval.

After this certification, cease major development and move FORGE into maintenance mode.

## SEAL revision record

SEAL start HEAD: `a205cdd1bcac3c29c1e105c265e20cec5856e5a9`  
SEAL documentation commit: `7152618eccaaa643919e41b59f5180c46f782731`  
Exact revision requalified after SEAL documentation: `7152618eccaaa643919e41b59f5180c46f782731`  
Evidence path: `qualification/independent/host/seal-7152618/`
