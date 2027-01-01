# Packaging

## Reference application

`forge-ref` reports a version, validates `/etc/forge-ref/config.ini`, and emits a deterministic health document. Required config keys are `environment`, `health_token`, and `log_level`. The qualification token is `forge-ref-ok`.

Runtime dependency: `python3 >= 3.9`.

## RPM

- Spec: `packaging/rpm/forge-ref.spec`
- Build: `./scripts/build-rpm.sh 1.0.0 1.1.0`
- Build root: `/var/tmp/forge-rpmbuild`
- Config handling: `%config(noreplace)`
- Architecture: `noarch`
- Reproducibility controls: `SOURCE_DATE_EPOCH` default `1700000000`, `%clamp_mtime_to_source_date_epoch`, `%use_source_date_epoch_as_buildtime`

Measured rpmlint result on the independent qualification host for the exact-commit binary RPMs: 0 errors, 0 warnings. Evidence: `qualification/independent/host/exact-32f3582/logs/rpmlint.log`.

Unsigned RPM 1.0.0 rebuilds on exact engineering commit `32f3582` matched:
`dc20fa706fdbdd77ef514bc0e91de297cd2f9aa97a5a8a10402f14c2946bb615`.

RPM header signing mutates package bytes. Signed hashes are recorded separately in `qualification/ARTIFACT-INVENTORY.md`.

## DEB

- Packaging: `packaging/deb/debian/`
- Build: `./scripts/build-deb.sh 1.0.0 1.1.0`
- Preferred path: debhelper (`dpkg-buildpackage`)
- Offline fallback: `debian/rules.nodh` when `dh` is unavailable
- Config handling: Debian conffile `/etc/forge-ref/config.ini`
- Build root: `/var/tmp/forge-deb-work`
- Reproducibility control: `SOURCE_DATE_EPOCH` default `1700000000`

Independent host lintian on `0432c52` reported the warning `initial-upload-closes-no-bugs`. That warning is expected for a package that is not an upload to the Debian archive. No Debian bug number was invented. ASCENDANT added `packaging/deb/debian/forge-ref.lintian-overrides` documenting that fact. Subsequent lintian on Ubuntu 24.04 produced no findings. Evidence: `qualification/independent/host/ascendant/logs/lintian.log`.

Unsigned DEB 1.0.0 rebuilds on exact engineering commit `32f3582` matched:
`b57f94cfe42b7004abc594c7f470739e7b336139476ef15c59d67f39d5bef7f4`.

## Source archives

`./scripts/make-source-archive.sh <version>` writes deterministic tarballs under `dist/sources/` with normalized ownership, permissions, and timestamps. Bytecode caches are excluded.

Exact-commit unsigned source-archive rebuilds for 1.0.0 matched:
`640c816409b96ff4215418e33e245967e0022d0ab64130ad7cb74b5be4737d4c`.

## Optional kernel-module packaging

See `docs/engineering/GPU-KERNEL-PACKAGING.md`. That path is optional and separate from `forge-ref`.
