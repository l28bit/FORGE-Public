# Contributing

FORGE is in maintenance mode. Contributions are limited to verified defects,
security remediation, documentation corrections, and qualification
regressions.

## Ground rules

- Do not request or expect access to private infrastructure, signing keys, or
  privileged credentials.
- Do not submit NVIDIA proprietary source, binaries, or driver installers.
- Do not add production signing or binary publication.
- Do not rewrite original qualification evidence. Label any sanitized
  representation as a public representation.
- Keep GitHub Actions permissions at least privilege and pin Actions to full
  commit SHAs.
- Run packaging builds on a Linux filesystem.

## Local checks

```bash
make check
./scripts/security-scan.sh
```

RPM contributors should also run:

```bash
./scripts/build-rpm.sh 1.0.0 1.1.0
bash tests/unit/test-rpm-artifact-select.sh
```

## Pull requests

Public pull requests run GitHub-hosted CI only. Workflows triggered by
untrusted pull requests must not receive repository secrets.

By submitting a contribution under the currently declared MIT license, you
agree that the contribution is your original work or that you have the right
to submit it under that license. If Apache-2.0 is later approved as the
application license, contribution terms will be updated in this file.

## Licensing

- Application, packaging, scripts, tests, and documentation: MIT, with
  Apache-2.0 prepared as a proposed replacement pending explicit approval
- Original reference kernel module: GPL-2.0-only

Do not remove existing copyright or license notices.
