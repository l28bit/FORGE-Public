# Architecture

OPERATION FORGE qualifies Linux packaging with a small reference application, native packages, local repositories, a Nix flake, and executable tests.

This is an independent engineering portfolio.

## Components

- `forge-ref`: Python 3 standard-library CLI
  - `version`
  - `validate`
  - `health` / `self-test`
  - `show-config`
- Native RPM packaging in `packaging/rpm/forge-ref.spec`
- Native DEB packaging in `packaging/deb/debian/`
- Local RPM repository publisher using `createrepo_c`
- Local APT repository publisher using `apt-ftparchive`
- Nix flake for package build, unit checks, and a development shell
- Qualification scripts for signing, SBOM generation, security scanning, reproducibility, and trust validation
- Optional reference kernel-module demonstration under `demo/kmod/`

## Installed layout

| Path | Purpose |
|---|---|
| `/usr/bin/forge-ref` | CLI entry point |
| `/usr/share/forge-ref/lib/forge_ref/` | Python package |
| `/usr/share/forge-ref/VERSION` | Installed version stamp |
| `/etc/forge-ref/config.ini` | Configuration file (`noreplace` / conffile) |
| `/usr/share/man/man1/forge-ref.1*` | Manual page |

Python modules live under `/usr/share/forge-ref/lib` so the RPM payload does not place architecture-independent files in `/usr/lib`.

## Versioning

`VERSION` is the source of truth. Qualification builds stamp `1.0.0` and `1.1.0` into source archives so upgrade, downgrade, and rollback can be executed against real package-manager state.

## Build isolation

RPM and DEB builds run on a Linux filesystem under `/var/tmp` because Windows-mounted trees force mode `0777` and break package metadata. Independent qualification used an isolated independent-host workspace at `<independent-qualification-workspace>`.

## Trust model

Qualification uses an ephemeral local key named `FORGE Qualification Test Key`. Private key material stays in gitignored `keys/` and `/var/tmp/forge-qualification-gnupg`. Production signing is a separate, currently disabled process described in `docs/security/RELEASE-TRUST-ARCHITECTURE.md`.

## Optional kernel-module path

`demo/kmod` and `packaging/rpm/forge-refmod.spec` demonstrate kernel-aware packaging with an original reference module. That path is optional and is not installed by `forge-ref`.
