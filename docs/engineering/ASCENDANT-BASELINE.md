# OPERATION FORGE ASCENDANT baseline

Date: 2026-12-31  
Canonical repository: `https://github.com/l28bit/FORGE`  
Branch: `dev/packaging-qualification`  
Pull request: `https://github.com/l28bit/FORGE/pull/1`  
Previously qualified commit: `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0`  
Starting classification: **CONDITIONALLY QUALIFIED**

This is an independent engineering portfolio. It is not NVIDIA employment work product.

## Repository state at ASCENDANT start

- Working tree: clean
- HEAD: `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0`
- HEAD matches `origin/dev/packaging-qualification`
- PR #1: OPEN, MERGEABLE, head `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0`
- Repository visibility: PRIVATE
- GitHub Actions on `0432c52`: push `53016037402` success; pull request `53016043761` success

## Preserved FINALITY baseline

| Metric | Value |
|---|---|
| Qualification result rows | 67 PASSED |
| Named assertions excluding suite-complete markers | 60 |
| Unit tests | 6/6 |
| Detached signatures | 8/8 verified |
| Distributions | Ubuntu 24.04, Debian 12, Fedora 43, Rocky Linux 9 |
| Package formats | RPM, DEB, Nix |
| Architectures | x86_64 and QEMU-emulated aarch64 |
| RPM/DEB upgrade and rollback | PASSED |
| Configuration preservation | PASSED |
| Signed RPM and APT repositories | PASSED |
| GitHub Actions | PASSED |

Evidence remains under `qualification/results/` and `qualification/logs/`. Binary packages remain in local gitignored `dist/`.

## Outstanding items

| Item | Class | Notes |
|---|---|---|
| Independent reproduction on the independent qualification host | mandatory | FINALITY ran on Fedora 43 WSL and local Podman. The independent qualification host is available for independent qualification. |
| Expanded supply-chain inventory and scan | mandatory | Previous scan covered 7 identifiers only. |
| Standards-oriented SBOM covering dependencies, images, and Actions | mandatory | Current SBOM is SPDX-like and artifact-focused. |
| lintian `initial-upload-closes-no-bugs` | mandatory to investigate | Do not invent Debian bug numbers. Document if the warning is expected for a non-archive package. |
| lintian skipped on Fedora security-scan host | mandatory to execute elsewhere | lintian belongs on Debian/Ubuntu, not Fedora. |
| RPM and DEB packaging quality re-check | mandatory | rpmlint previously reported 0 errors and 0 warnings. |
| Reproducible unsigned builds | mandatory | Source archives already use stable timestamps. Package hashes after signing are expected to differ. |
| Failure-injection expansion | mandatory | Existing rollback suite covers corrupt packages, failed upgrade, missing dependency, and version rollback. Additional disposable-environment cases remain. |
| Release trust architecture documentation | mandatory | Qualification signing exists. Production signing must stay disabled. |
| Native ARM64 hardware | externally blocked unless hardware is found | Existing aarch64 evidence is QEMU. Native ARM64 is outside qualified scope unless hardware appears. |
| Production signing, publication, merge, public visibility | intentionally excluded | Requires Christopher's explicit approval. |
| GPU kernel packaging demonstration | optional | Must not destabilize `forge-ref`. No proprietary NVIDIA redistribution without license review. |
| Paid ARM or GPU cloud capacity | intentionally excluded | Do not provision paid infrastructure without approval. |
| Host changes on the independent qualification host: storage pools, GPU drivers, boot, networking | intentionally excluded | Isolated workspace only. |

## Declared release scope for ASCENDANT

The intended release candidate is a private, unpublished packaging qualification portfolio:

- `forge-ref` 1.0.0 and 1.1.0
- RPM, DEB, and Nix packaging
- Local signed repositories
- Qualification signing with disposable test keys
- x86_64 distribution qualification
- QEMU-backed aarch64 Nix qualification
- GitHub Actions with publication disabled

Out of scope unless later authorized:

- Production repository publication
- Production signing keys
- Native ARM64 hardware support
- Redistribution of proprietary NVIDIA driver binaries
- Public repository visibility

## Independent qualification host discovery at baseline

| Check | Result |
|---|---|
| Reachability | SSH to the independent qualification host succeeded |
| Hostname | `qualification-host` |
| OS | Rocky Linux 9.9 |
| Architecture | x86_64 |
| CPU | x86_64 CPU with VT-x |
| Memory | capacity omitted from public representation |
| Root filesystem | capacity omitted from public representation |
| Home filesystem | capacity omitted from public representation |
| KVM | `/dev/kvm` present; `qemu-kvm` installed |
| Libvirt | `virsh` available; no running domains at discovery |
| Containers | Podman 5.8.2 available; Docker daemon not usable without additional access |
| Build tools | git, python3, make, gcc, rpmbuild, createrepo_c present |
| Missing on host PATH | rpmlint, dpkg-buildpackage, lintian, nix, syft, grype, trivy, osv-scanner |

Independent work will use `<independent-qualification-workspace>` and will not modify existing libvirt images, storage pools, GPU drivers, boot configuration, or host networking.
