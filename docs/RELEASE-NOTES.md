# Release notes

Version: `v1.0.0`  
Status: privately released as a signed source tag  
Pull request: `https://github.com/l28bit/FORGE/pull/1`  
Qualified source: `25f8f2637fc817ff8c5a96bbc068edd5a54e896b`  
Tag target: `aa76c7c6dbebfdedbd545bcad7e7e15be6d66528`

This is an independent engineering portfolio by Christopher Jones. It is not NVIDIA employment work product.

## What this release contains

- `forge-ref` 1.0.0 and 1.1.0
- RPM packaging for Fedora 43 and Rocky Linux 9
- DEB packaging for Ubuntu 24.04 and Debian 12
- Nix flake for `x86_64-linux` and QEMU-backed `aarch64-linux`
- Local signed RPM and APT repositories
- Qualification signing with disposable test keys
- Lifecycle, repository, rollback, and expanded fault tests
- Independent host qualification evidence

## Qualification

OPERATION FORGE FINALITY established the original packaging qualification at `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0`.

OPERATION FORGE ASCENDANT independently reproduced that qualification on the independent qualification host and closed remaining packaging, reproducibility, supply-chain, trust, and failure-injection gaps.

OPERATION FORGE SEAL certifies the release candidate against the declared scope in `docs/engineering/FORGE-SEAL.md`.

OPERATION FORGE LEGACY merged pull request `#1` and created the private signed source tag `v1.0.0`. See `docs/engineering/FORGE-LEGACY.md`.

## Not included

- Production signing
- Public or private package publication
- Native ARM64 hardware qualification
- NVIDIA driver qualification or redistribution
- A public GitHub Release
- A claim that the project is vulnerability-free

## Upgrade and configuration

RPM packages use `%config(noreplace)`. Debian packages declare `/etc/forge-ref/config.ini` as a conffile. Qualification verified that a local configuration edit survived upgrade.

## Known limitations

See `docs/engineering/FORGE-SEAL.md` and `docs/engineering/FORGE-LEGACY.md`.
