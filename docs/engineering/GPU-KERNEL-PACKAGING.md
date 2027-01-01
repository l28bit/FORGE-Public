# GPU kernel packaging demonstration

Date: 2026-12-31  
Status: optional demonstration  
Host: disposable Ubuntu 24.04.5 VM on the independent qualification host  

This demonstration validates kernel-aware packaging and compatibility checks. It does not develop, install, or qualify an NVIDIA GPU driver.

FORGE is an independent engineering portfolio. It is not NVIDIA employment work product.

## Why a reference module was used

Actual NVIDIA driver qualification requires:

- NVIDIA hardware
- legally redistributable driver source or installer inputs
- a license review before any redistribution

Those inputs were not available for this release. GPU drivers on the independent qualification host were left unchanged. The demonstration therefore uses an original GPL-2.0-only reference module, `forge_refmod`, and records that distinction explicitly.

## What was implemented

| Item | Location |
|---|---|
| Reference module source | `demo/kmod/forge_refmod.c` |
| Kernel Makefile | `demo/kmod/Makefile` |
| DKMS metadata | `demo/kmod/dkms.conf` |
| Preflight checks | `demo/kmod/preflight.sh` |
| Optional RPM spec | `packaging/rpm/forge-refmod.spec` |

The reference module logs load and unload messages. It contains no NVIDIA source or binaries.

## Preflight coverage

`preflight.sh` records:

- kernel version from `uname -r`
- architecture
- Secure Boot state from `mokutil` when available
- `gcc` and `make`
- kernel headers at `/lib/modules/$(uname -r)/build`
- DKMS presence
- UEFI versus BIOS firmware

The optional RPM spec installs sources under `/usr/src/forge-refmod-1.0.0` and uses DKMS add/build/install on post-install, with DKMS remove on pre-uninstall.

## Executed VM result

Disposable Ubuntu cloud VM, kernel `6.8.0-155-generic`, x86_64:

| Check | Result |
|---|---|
| Preflight | PASSED; headers present; DKMS present |
| Secure Boot | `unavailable`; firmware reported `bios-or-unknown` |
| Out-of-tree build | PASSED; `forge_refmod.ko` produced |
| `insmod` / `lsmod` / `rmmod` | PASSED |
| DKMS add, build, install | PASSED; module installed to `/lib/modules/6.8.0-155-generic/updates/dkms/` |
| `modprobe forge_refmod` | PASSED |
| DKMS remove | PASSED |

Evidence: `qualification/independent/host/ascendant/logs/kmod-vm.log`.

The compiler warned that `gcc-13` `13.3.0-6ubuntu2~24.04.2` differed from the kernel build compiler `13.3.0-6ubuntu2~24.04.1`. The module still built and loaded. BTF generation was skipped because `vmlinux` was unavailable.

DKMS generated a local MOK signing key because no module-signing key was present. EFI variables were not supported on the disposable VM, so the certificate was not enrolled.

## Kernel ABI, upgrade, Secure Boot, and recovery

- Kernel modules are tied to the running kernel ABI. A kernel upgrade requires headers for the new kernel and a DKMS rebuild.
- This demonstration rebuilt against the running VM kernel. It did not perform a live kernel upgrade.
- Secure Boot systems reject unsigned modules unless the module is signed with an enrolled key. Production NVIDIA packaging on Secure Boot hosts requires a documented MOK or vendor-signing process.
- Recovery path used here: `rmmod`, then `dkms remove --all`. A failed driver install on a GPU host should keep a known-good previous kernel and module package available, and should not replace the host driver without a recovery console.
- independent qualification host drivers, boot configuration, and kernel packages were not modified.

## Licensing and redistribution

No NVIDIA installer, `.run` file, firmware, or kernel module was downloaded or packaged. Redistribution of proprietary NVIDIA material remains out of scope until licensing and redistribution permissions are verified.

## Release impact

This demonstration is optional. It is not part of the `forge-ref` package payload and is not required to install, upgrade, or remove `forge-ref`.
