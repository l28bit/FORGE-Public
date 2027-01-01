# Interview guide

Independent OPERATION FORGE portfolio by Christopher Jones. This is not NVIDIA employment work product.

## What the project is

FORGE is a packaging and release-engineering qualification project. `forge-ref` is intentionally small so the engineering work stays on package construction, repositories, upgrade semantics, signing, rollback, and evidence.

## Architectural decisions

- Python standard library only, so the runtime dependency is the distribution `python3` package.
- Modules installed under `/usr/share/forge-ref/lib` after rpmlint reported `only-non-binary-in-usr-lib`.
- `%config(noreplace)` and Debian conffiles so local configuration survives upgrade.
- Builds on `/var/tmp` because Windows-mounted filesystems force mode `0777`.
- Local repositories instead of public publication, because the release is a private qualification portfolio.
- Ephemeral qualification keys, with production signing designed but disabled.
- Nix flake locked to nixpkgs `nixos-24.11` revision `50ab793786d9de88ee30ec4e4c24fb4236fc2674`.
- Optional reference kernel module instead of redistributing NVIDIA driver material.

## Implementation tradeoffs

- `forge-ref` is `noarch`. That simplifies RPM delivery and means RPM architecture rejection is not demonstrated by the application package. DEB architecture rejection is tested with an `arm64` fixture.
- Runtime dependency `python3 >= 3.9` is unpinned so each distribution provides its supported interpreter. Exact versions were inventoried separately.
- Unsigned builds are the reproducibility target. RPM header signing mutates package bytes, so signed hashes are not expected to match across keys or rebuilds.
- QEMU user-mode `aarch64` proves the flake can build and run when the guest reports `aarch64`. It does not prove native ARM64 hardware support.
- Disposable containers and cloud VMs isolate destructive tests from the engineering hosts.

## Observed failures and corrections

- Rocky Linux 9 `rpm --addsign` printed help and left RPMs unsigned. Signing now prefers `rpmsign --addsign`.
- A shared GnuPG home exported two keys with the same name. Key export now uses the fingerprint.
- APT repository tests failed until the qualification public key was imported into the client GnuPG home.
- DNF unavailable-repository testing initially succeeded because `forge-ref` was still installed. The test now removes the package first and requires an actual install.
- lintian reported `initial-upload-closes-no-bugs`. The warning was documented with an override. No Debian bug number was fabricated.
- Trust-architecture revocation failed until the automatically generated revocation certificate was un-commented and imported.
- Independent clone of the private GitHub repository failed on the independent qualification host because the host token was invalid. Qualification sources were transferred by Git bundle and later by source archive.
- Pull-request review found that signing required both package families, overwrote `~/.rpmmacros`, and that malformed configuration interpolation escaped as an uncaught exception. Signing now scans only existing artifact directories, passes RPM macros per invocation, and configuration loading disables interpolation and reports configuration errors.

## Security boundaries

- Qualification keys are not production keys.
- Publication workflows fail closed.
- Clients must verify repository metadata and package signatures.
- Tampered metadata and untrusted APT repositories are rejected in tests.
- Host fault injection is forbidden. Disk-full and interrupt tests run in disposable environments.
- Scanner silence is not treated as proof of a vulnerability-free system.
- NVIDIA proprietary drivers were not downloaded, packaged, or installed on the independent qualification host.

## Remaining limitations

- Native ARM64 hardware was unavailable. An unavailable ARM64 lab host timed out over SSH; the independent qualification host and the engineering workstation are x86_64.
- Production signing, publication, merge, and public visibility remain unauthorized.
- Qualification container images contain distribution CVEs, including Debian Critical findings without reported fixes at scan time.
- CI container images use floating tags.
- Nix `aarch64-linux` required sandboxing to be disabled under QEMU.
- The kernel-module demonstration did not perform a live kernel upgrade and did not enroll a Secure Boot key.
- Production signing, publication, merge, and public visibility still require Christopher Jones's explicit approval.

## How to demonstrate the work

```bash
make check
./scripts/demo.sh
./scripts/reproducibility.sh
./scripts/trust-architecture-validate.sh
```

Then inspect `docs/engineering/FORGE-SEAL.md`, `docs/qualification/FINAL-QUALIFICATION.md`, and `qualification/independent/host/`.

## SEAL certification notes

- `32f3582` is the latest engineering commit that received exact-commit qualification during ASCENDANT. It was not the pull-request head at SEAL start.
- Unsigned RPM, DEB, and source rebuilds are byte-identical MATCH results. Nix evidence was originally functional flake check/build/runtime success. SEAL records Nix two-build store-path comparison separately.
- Do not describe QEMU aarch64 execution as native ARM64 qualification.
- Do not describe qualification-image CVE silence as a vulnerability-free product.
