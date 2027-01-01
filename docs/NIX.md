# Nix

`flake.nix` defines:

- `packages.<system>.default` — `forge-ref`
- `checks.<system>.package`
- `checks.<system>.unit`
- `devShells.<system>.default`

Locked nixpkgs:

- input: `github:NixOS/nixpkgs/nixos-24.11`
- revision: `50ab793786d9de88ee30ec4e4c24fb4236fc2674`

## Local execution

```bash
nix flake check --print-build-logs
nix build .#default
./result/bin/forge-ref version
./result/bin/forge-ref validate
./result/bin/forge-ref health
```

## Measured results

Independent host qualification of `0432c52` on `x86_64-linux` in a `nixos/nix` container:

- `nix flake check`: PASSED
- `nix build .#default`: PASSED
- runtime `version` / `validate` / `health`: PASSED

Evidence: `qualification/independent/host/logs/nix-x86_64.log`.

Runtime closure listing recorded 23 store paths, including `python3-3.12.8`, `glibc-2.40-66`, `openssl-3.3.3`, and `forge-ref-1.0.0`. Evidence: `qualification/independent/host/supply-chain/nix-closure.txt`.

`aarch64-linux` was previously executed in a QEMU-backed `nixos/nix` container that reported `uname=aarch64`. `nix flake check` and `nix build .#packages.aarch64-linux.default` passed, and the store binary passed `version`, `validate`, and `health`. The successful emulated build required `sandbox = false` because Nix could not load a seccomp BPF program under QEMU. Evidence: `qualification/logs/nix-aarch64.log`.

Native ARM64 hardware was not available. The independent qualification host is x86_64. `podman --arch arm64` on the independent qualification host failed with an Exec format error. Emulated execution is not native hardware qualification.

Nix qualification evidence is functional: flake check, build, and runtime health. That is distinct from the unsigned RPM/DEB SHA-256 MATCH results. Because the flake uses `src = self`, a recorded Nix store path is valid only for the exact tree that was built. SEAL records two-build store-path comparison for a frozen revision separately from RPM and DEB hashes.

The flake install uses `DESTDIR=$out PREFIX=` so files land in `$out/bin`, `$out/share`, and `$out/etc`. The wrapper sets `PYTHONPATH`, `FORGE_REF_CONFIG`, and `FORGE_REF_ROOT`.
