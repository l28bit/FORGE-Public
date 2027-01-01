# Public candidate qualification

Date: 2027-01-01  
Qualified public revision: `ad1d7ac58334978cb3e02c6dfac9739024744cd8`  
Original `v1.0.0` qualification transferred automatically: no  

This record covers independent execution against the exact sanitized public
candidate. Original private `v1.0.0` evidence remains labeled as a public
representation under `qualification/`.

## Host environments

Clean checkouts used a Linux filesystem path containing `src`, `source`,
spaces, and nested directories. No private engineering archive or independent
qualification host was required.

| Environment | Role |
|---|---|
| Fedora 43 x86_64 | RPM, SRPM, lifecycle, signed DNF repository, rollback, Nix |
| Rocky Linux 9 container | RPM lifecycle and rollback |
| Ubuntu 24.04 container | DEB lifecycle, APT repository, rollback, DEB reproducibility |
| Debian 12 container | DEB lifecycle and rollback |
| QEMU user-mode aarch64 | Nix `aarch64-linux` build and runtime |

## Results

| Check | Result |
|---|---|
| Unit tests | PASSED, 7/7 |
| Shell strict-mode scan | PASSED |
| RPM and SRPM builds 1.0.0 and 1.1.0 | PASSED |
| RPM artifact-selection regression | PASSED |
| RPM install, upgrade, config preservation, downgrade | PASSED |
| RPM rollback | PASSED |
| Signed RPM repository metadata | PASSED |
| DNF `gpgcheck=1` and `repo_gpgcheck=1` | PASSED |
| Tampered RPM metadata rejection | PASSED |
| DEB builds 1.0.0 and 1.1.0 | PASSED |
| DEB install, upgrade, config preservation, downgrade | PASSED |
| DEB rollback | PASSED |
| Signed APT `InRelease` verification | PASSED |
| Tampered APT metadata rejection | PASSED |
| Unsigned source-archive rebuilds | MATCH `946bda2cf35511a0fc7877aec14262e6569b288d15031f14695471c0cd4a0df0` |
| Unsigned RPM rebuilds | MATCH `9bdacf364c4f15785c417b70ff949bb264657602dd77b7d140ff1a26bc0a3d5b` |
| Unsigned SRPM rebuilds | MATCH `6733f86c52e6c0417d070203da77c1225f0facb9fdaf6b2b3c2d1ed68c8c3894` |
| Unsigned DEB rebuilds | MATCH `f6449670378726a0b75a7c7478bb13927681e0da037cb053b05f9727577d0f98` |
| Nix `x86_64-linux` flake check and build | PASSED |
| Nix `aarch64-linux` QEMU-backed build and runtime | PASSED |
| Native ARM64 hardware | Not qualified |

## Limitations

- Fedora 43 with an incomplete Debian toolchain cannot complete
  `scripts/reproducibility.sh` DEB comparison. Unsigned DEB MATCH was recorded
  on Ubuntu 24.04. Unsigned RPM MATCH was recorded on Fedora 43.
- Nix `aarch64-linux` required `extra-platforms=aarch64-linux` and disabled
  sandboxing under QEMU user-mode emulation.
- Production signing remains disabled.
- Binary publication remains disabled.
- Distribution image CVEs remain documented from the original scans.
- This public candidate is a modified source tree. Original `v1.0.0` hashes
  are historical evidence for the original qualified revision.

## Licensing review

- Application license currently declared: MIT
- Proposed application license: Apache-2.0, pending explicit approval
- Previous MIT grants retained
- Reference kernel module: GPL-2.0-only
- No NVIDIA proprietary material identified in this public tree
