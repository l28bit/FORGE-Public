# Third-party notices

FORGE does not vendor third-party application libraries. The runtime
application uses the Python standard library only.

External components used to build, test, or qualify FORGE remain under
their own licenses and are not redistributed as FORGE source:

| Component | Role | Typical license |
|---|---|---|
| Python 3 | Runtime and tests | PSF |
| RPM, rpmbuild, createrepo_c, rpmlint | RPM packaging and lint | GPL and related distribution licenses |
| dpkg, debhelper, apt-ftparchive, lintian | DEB packaging and lint | GPL and related distribution licenses |
| Nix / nixpkgs `nixos-24.11` | Flake builds | nixpkgs package licenses |
| `actions/checkout` | CI checkout | MIT |
| `cachix/install-nix-action` | CI Nix installation | MIT |
| Linux kernel headers | Optional reference-module build | GPL-2.0 |
| Syft, Grype, OSV-Scanner | Supply-chain evidence | Tool-specific open-source licenses |

SPDX and CycloneDX inventories under `qualification/independent/host/supply-chain/`
are qualification evidence. They describe scanned environments and are not
incorporated FORGE source.

The original reference kernel module is FORGE source licensed GPL-2.0-only.
It is not third-party NVIDIA material.
