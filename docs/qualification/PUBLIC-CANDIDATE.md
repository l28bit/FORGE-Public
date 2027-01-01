# Public candidate qualification

Status: publication-candidate revision
`4394dbe13a173fa92f6f7df1e3a7eb8ab04c2ac4` completed the mandatory public
gates. This documentation revision records those results and is requalified
independently before publication. Qualification is not transferred
automatically from earlier revisions.

Original `v1.0.0` qualification is not transferred to this modified public
source tree. Earlier public-candidate results for
`ad1d7ac58334978cb3e02c6dfac9739024744cd8` are historical.

## Declared scope

- Independent execution without private repository credentials
- No private infrastructure access
- Fedora 43 host qualification of the exact public checkout
- Ubuntu 24.04, Rocky Linux 9, and Debian 12 container qualification
- Nix `x86_64-linux` and QEMU-backed `aarch64-linux`
- Native ARM64 hardware remains unqualified
- Production signing disabled
- Binary publication disabled

## Publication-candidate results

Revision: `4394dbe13a173fa92f6f7df1e3a7eb8ab04c2ac4`

| Check | Result |
|---|---|
| Unit tests | PASSED |
| License consistency | PASSED |
| Secret scanning | PASSED |
| RPM and SRPM builds | PASSED |
| RPM artifact-selector regression | PASSED |
| Installation and removal | PASSED |
| Configuration preservation | PASSED |
| Upgrade and downgrade | PASSED |
| Rollback | PASSED |
| Signed RPM repository metadata | PASSED |
| Tampered RPM metadata rejection | PASSED |
| DNF `gpgcheck` and `repo_gpgcheck` | PASSED |
| Signed APT repository metadata | PASSED |
| Tampered APT metadata rejection | PASSED |
| Unsigned reproducibility comparisons | PASSED |
| Nix flake check and `x86_64-linux` build | PASSED |
| Nix QEMU-backed `aarch64-linux` | PASSED |
| Rocky Linux 9 RPM lifecycle | PASSED |
| Debian 12 DEB lifecycle | PASSED |
| Public-history inspection | PASSED |

## Unsigned reproducibility of the publication candidate

These hashes belong to `4394dbe13a173fa92f6f7df1e3a7eb8ab04c2ac4`. The
deterministic source archive does not include `docs/qualification/`, so later
qualification-record edits do not by themselves change these package hashes.
The publication revision is still requalified as an exact Git source tree.

| Artifact | Status | SHA-256 |
|---|---|---|
| Source archive | MATCH | `afe6603b63de3e32a41276629a4e68ed3881bd38f482e72bd91bbf71a2b37cc8` |
| RPM binary | MATCH | `03e6051f8b8304a67f3a9ad9e43f665976ea1a118c761376623d46ebe61fce1b` |
| SRPM | MATCH | `b67932817c7ee70f2d408037371882d9b196328e453daecea19e7cd9276d2daf` |
| DEB | MATCH | `ae67b3ca9312f31e526be2226e7613d557722fc82d36a23518f10b436ca084f7` |

## Licensing candidate

Revision `f0020c29240c1083232bba98210457ddd43afb41` previously passed the same
mandatory gates. Those results are historical for the Apache-2.0 licensing
tree and are not transferred onto later documentation revisions.

## Final publication revision

The commit that records this file is the final publication candidate. It is
requalified against the same mandatory gates before the public source tag is
created. Exact publication-revision hashes are recorded in the signed public
tag annotation after that requalification.
