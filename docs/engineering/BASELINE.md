# OPERATION FORGE baseline

Date: 2026-12-30  
Canonical repository: `https://github.com/l28bit/FORGE` (private)  
Default branch at discovery: `main`  
Initial remote commit: `637f4b0763c3a0266f40acc9d5c5467a8fa526ed` (`Initial commit`, tree contained only `README.md`)

This is an independent engineering project. It is not NVIDIA employment work product.

## Discovery result

No prior OPERATION FORGE packaging implementation was found.

Searched locations included:

- `<local-qualification-workspace>` — canonical local workspace; at the start of recovery it was the clone target for the empty GitHub repository
- `<local-workspace-root>\unrelated-local-workspace` — unrelated workspace with no FORGE packaging sources, commits, or test evidence
- Other `<local-workspace-root>` trees whose names contain `FORGE` — these are unrelated-product-family/product names (`unrelated-product-tree`, `unrelated-product-tree`, transfer-forge helpers) and are unrelated to this packaging project
- GitHub `l28bit/FORGE` — private repository whose only history was the initial README commit

Plans, chat transcripts, and engineering specifications were treated as requirements, not as implemented code. No existing RPM spec, Debian packaging, Nix flake, repository publisher, signing pipeline, or qualification evidence was available to import.

## Decision

Initialize FORGE as a new standalone engineering project in `l28bit/FORGE`, preserving the remote initial commit as the branch base.

## Host baseline used for qualification

| Surface | Role |
|---|---|
| Fedora 43 WSL (`FedoraLinux-43`) | RPM build, rpmlint, createrepo_c, RPM lifecycle/repo/rollback |
| Podman Ubuntu 24.04 | DEB lifecycle, APT repository, lintian, DEB rollback |
| Podman 5.8.3 | Cross-distribution matrix and Nix flake execution |
| GitHub CLI | Authenticated HTTPS access to private `l28bit/FORGE` |

The WSL guest named `local-wsl-guest` was Fedora 43 at requalification time and was not used as a Debian host.

Unavailable at qualification time:

- Native Windows `nix`
- Nix on the WSL guests
- A dedicated Ubuntu WSL distribution
- Docker Desktop daemon (Podman was used instead)
- Executed GitHub Actions runs (workflows exist; first push had not yet occurred when this baseline was recorded)
