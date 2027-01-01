#!/usr/bin/env bash
# Generate a simple SPDX-like SBOM and release manifest from built artifacts.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
OUT="${ROOT}/dist/release"
mkdir -p "${OUT}"
VERSION="$(forge_version)"
COMMIT="$(git -C "${ROOT}" rev-parse --verify HEAD 2>/dev/null || echo UNCOMMITTED)"

python3 - "${ROOT}" "${OUT}" "${VERSION}" "${COMMIT}" <<'PY'
import hashlib, json, os, sys, time
from pathlib import Path

root, out, version, commit = sys.argv[1:]
root_p = Path(root)
out_p = Path(out)

def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

artifacts = []
for folder in (root_p / "dist" / "rpm", root_p / "dist" / "deb", root_p / "dist" / "sources"):
    if not folder.exists():
        continue
    for path in sorted(folder.iterdir()):
        if path.suffix in {".rpm", ".deb", ".gz"} or path.name.endswith(".tar.gz"):
            artifacts.append({
                "name": path.name,
                "path": str(path.relative_to(root_p)).replace("\\", "/"),
                "sha256": sha256(path),
                "size": path.stat().st_size,
            })

sbom = {
    "spdxVersion": "SPDX-2.3",
    "dataLicense": "CC0-1.0",
    "SPDXID": "SPDXRef-DOCUMENT",
    "name": f"forge-ref-{version}",
    "documentNamespace": f"https://github.com/l28bit/FORGE/sbom/{commit}",
    "creationInfo": {
        "created": time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime()),
        "creators": ["Tool: forge-generate-sbom", "Person: Christopher Jones"],
    },
    "packages": [
        {
            "name": "forge-ref",
            "SPDXID": "SPDXRef-Package-forge-ref",
            "versionInfo": version,
            "downloadLocation": "https://github.com/l28bit/FORGE",
            "licenseConcluded": "MIT",
            "filesAnalyzed": False,
            "comment": "Runtime dependency: python3 >= 3.9 from the target distribution.",
        }
    ],
    "artifacts": artifacts,
}

manifest = {
    "project": "OPERATION FORGE",
    "application": "forge-ref",
    "version": version,
    "git_commit": commit,
    "artifacts": artifacts,
    "signing_identity": "FORGE Qualification Test Key <forge-qualification@localhost>",
    "publishing": "disabled",
}

(out_p / "sbom.spdx.json").write_text(json.dumps(sbom, indent=2) + "\n", encoding="utf-8")
(out_p / "release-manifest.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
print(f"wrote {out_p / 'sbom.spdx.json'}")
print(f"wrote {out_p / 'release-manifest.json'}")
PY
