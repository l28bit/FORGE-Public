# Reproducibility guide

Unsigned FORGE artifacts are compared by rebuilding twice with a fixed
`SOURCE_DATE_EPOCH`. Signed artifacts are expected to change when the
qualification key changes.

## Controls

- Default `SOURCE_DATE_EPOCH=1700000000`
- RPM `%clamp_mtime_to_source_date_epoch` and `%use_source_date_epoch_as_buildtime`
- Source archives created by `scripts/make-source-archive.sh`
- Builds executed on a Linux filesystem under `/var/tmp`

## Procedure

```bash
export SOURCE_DATE_EPOCH=1700000000
./scripts/reproducibility.sh
```

The script rebuilds unsigned RPM, SRPM, DEB, and source-archive outputs and
records SHA-256 comparisons in `qualification/results/reproducibility.json`.

## Interpretation

- `MATCH` means the two unsigned rebuilds produced identical bytes.
- `MISMATCH` is a qualification failure for the compared artifact.
- Signed RPM or DEB hashes from a previous key are not reproducibility
  evidence for a new key.

## Boundaries

Original `v1.0.0` MATCH hashes belong to the original qualified source
revision. A modified public candidate must be rebuilt and compared on its
own exact tree. QEMU-backed Nix `aarch64-linux` evidence is not native ARM64
hardware qualification.
