# Supply-chain qualification

Date: 2026-12-31  
Host: the independent qualification host, Rocky Linux 9.9, x86_64  
Source tree scanned: independent clone of `0432c52ffadf8ca54da96992d7db7fc9b6e6daa0`  
Evidence: `qualification/independent/host/supply-chain/`

This record expands coverage beyond the seven identifiers scanned during OPERATION FORGE FINALITY. A scanner returning no findings is not a claim that FORGE is vulnerability-free.

## Scanner versions and databases

| Tool | Version | Notes |
|---|---|---|
| Syft | 1.58.0 | SPDX and CycloneDX generation |
| Grype | 0.124.0 | Vulnerability DB schema `v6.1.11`, built `2026-12-31T06:20:45Z` |
| OSV-Scanner | 2.8.1 | Native source scan of the repository tree |

Scan timestamp: `2026-12-31T21:05:08Z`.  
Scanner versions: `qualification/independent/host/supply-chain/scanner-versions.txt`.

## Inventory

| Surface | Method | Result |
|---|---|---|
| Application source | Syft SPDX + CycloneDX | `source.spdx.json`, `source.cdx.json` |
| RPM 1.0.0 | Syft SPDX | `rpm-1.0.0.spdx.json` |
| DEB 1.0.0 | Syft SPDX | `deb-1.0.0.spdx.json` |
| Ubuntu 24.04, Debian 12, Fedora 43, Rocky Linux 9, `nixos/nix` images | Syft SPDX | image SBOMs under `supply-chain/` |
| Runtime Python after installing `python3` | package query | Ubuntu 3.12.3, Debian 3.11.2, Fedora 3.14.10, Rocky 3.9.25 |
| Nix runtime closure | `nix-store -qR` | 23 store paths, including `python3-3.12.8`, `glibc-2.40-66`, `openssl-3.3.3`, `forge-ref-1.0.0` |
| GitHub Actions | workflow review | `actions/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1` (`v7.0.1`); `cachix/install-nix-action@3dc140bfc76c49fbd4dd958429132e3746bcb086` (`v31`) |
| Direct application dependencies | source review | Python 3 standard library only |
| Declared package runtime dependency | RPM/DEB metadata | `python3 >= 3.9` |

`forge-ref` vendors no third-party libraries. Build dependencies are distribution packages: `make`, `python3`, `rpm-build` / `debhelper`, and signing tools.

## Findings

### `forge-ref` artifacts

| Target | Scanner | Matches |
|---|---|---|
| Source tree | Grype | 0 |
| RPM 1.0.0 | Grype | 0 |
| DEB 1.0.0 | Grype | 0 |
| Source tree | OSV-Scanner native | no supported lockfiles; 0 results |

The earlier FINALITY OSV custom scan of seven Git and GitHub Actions identifiers also returned 0 known vulnerabilities at `2026-12-30T23:01:00Z`. That result remains limited to those identifiers.

### Qualification environment images

These findings belong to the container images used to build and test packages. They are not vendored into `forge-ref`.

| Image | Grype matches | Critical | High | Notes |
|---|---|---|---|---|
| `debian:12` | 199 | 4 | 28 | Critical examples: `CVE-2026-151128` / `CVE-2026-151129` in `perl-base` 5.36.0-7+deb12u4; `CVE-2026-5450` in `libc6` / `libc-bin` 2.36-9+deb12u15. No fix versions were reported for those Critical matches. |
| `rockylinux:9` | 729 | 0 | 42 | High examples include `CVE-2026-119586` in `sqlite-libs` 3.34.1-11.el9_8 with fix `3.34.1-12.el9_9`. |
| `ubuntu:24.04` | 73 | 0 | 2 | High `CVE-2026-150246` in `login` / `passwd` with fix `1:4.13+dfsg1-4ubuntu3.4`. |
| `fedora:43` | 26 | 0 | 13 | High `sqlite-libs` and `dnf5` findings with available Fedora updates, including `sqlite-libs` fix `3.50.2-4.fc43` and `dnf5` fix `5.2.18.0-7.fc43`. |
| `nixos/nix:latest` | 75 | 1 | 42 | Critical `CVE-2026-7598` in `libssh2` 1.11.1 with no reported fix. Several `curl` 8.23.0 High findings list `8.24.0` as a fix. |

Full match lists are in the Grype JSON files. Preview rows are in `summary.json`.

## Investigation and remediation

- `forge-ref` has no application lockfile and no vendored third-party packages to upgrade.
- Runtime dependency `python3 >= 3.9` is intentionally unpinned so each distribution supplies its supported interpreter. Exact versions were inventoried on the qualification images.
- Container-image findings were investigated as environment risk. Qualification continued because the images are disposable build and test hosts, not shipped product payloads.
- Available distribution updates exist for several Fedora, Rocky, and Ubuntu High findings. Those updates were not applied to the published container tags during this run, because the qualification used the current official tags.
- Debian Critical findings without reported fixes remain an environment limitation of the `debian:12` tag used on 2026-12-31.
- CI workflows pin GitHub Actions to full commit SHAs. Container jobs still use floating tags `fedora:43` and `ubuntu:24.04`.
- No production packages were published, so image findings were not pushed to consumers.

## Coverage boundaries

- OSV-Scanner does not natively parse `flake.lock`, RPM specs, or Debian control files.
- Grype reported 0 matches for the `forge-ref` source, RPM, and DEB. That result covers the packages and databases available at the recorded timestamp.
- The Nix closure listing enumerates runtime store paths. It is not a full CVE scan of every nixpkgs derivation input.
- GitHub Actions dependencies were inventoried from workflow files and previously queried through OSV. They were not re-scanned with Grype as container images.
- Absence of findings is not evidence that unscanned or future database entries do not exist.

## Evidence files

- `qualification/independent/host/supply-chain/summary.json`
- `qualification/independent/host/supply-chain/scanner-versions.txt`
- `qualification/independent/host/supply-chain/nix-closure.txt`
- `qualification/independent/host/supply-chain/runtime-*-with-python3.txt`
- `qualification/results/vuln-scan.json`
