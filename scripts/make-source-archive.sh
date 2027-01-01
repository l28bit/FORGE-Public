#!/usr/bin/env bash
# Create a deterministic source archive for forge-ref.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

ROOT="$(forge_root)"
VERSION="${1:-$(forge_version)}"
NAME="forge-ref"
OUT_DIR="${ROOT}/dist/sources"
STAGE="$(mktemp -d /var/tmp/forge-src.XXXXXX)"
trap 'rm -rf "${STAGE}"' EXIT

need_cmd tar
need_cmd gzip
need_cmd install

mkdir -p "${OUT_DIR}"
DEST="${STAGE}/${NAME}-${VERSION}"
mkdir -p "${DEST}"

copy_tree() {
  local src="$1"
  local dst="$2"
  mkdir -p "${dst}"
  cp -a "${src}/." "${dst}/"
}

install -m 0644 "${ROOT}/VERSION" "${DEST}/VERSION"
# Stamp requested version into the archive without mutating the working tree.
printf '%s\n' "${VERSION}" > "${DEST}/VERSION"
install -m 0644 "${ROOT}/LICENSE" "${DEST}/LICENSE"
install -m 0644 "${ROOT}/LICENSE.MIT" "${DEST}/LICENSE.MIT"
install -m 0644 "${ROOT}/NOTICE" "${DEST}/NOTICE"
install -m 0644 "${ROOT}/README.md" "${DEST}/README.md"
install -m 0644 "${ROOT}/Makefile" "${DEST}/Makefile"
copy_tree "${ROOT}/src" "${DEST}/src"
copy_tree "${ROOT}/config" "${DEST}/config"
copy_tree "${ROOT}/man" "${DEST}/man"
copy_tree "${ROOT}/packaging" "${DEST}/packaging"
copy_tree "${ROOT}/tests" "${DEST}/tests"
find "${DEST}" -name '__pycache__' -type d -prune -exec rm -rf {} +
find "${DEST}" -name '*.pyc' -delete
mkdir -p "${DEST}/scripts"
install -m 0755 "${ROOT}/scripts/lib.sh" "${DEST}/scripts/lib.sh"

# Normalize permissions and metadata for reproducibility, including Windows mounts.
find "${DEST}" -type d -exec chmod 0755 {} +
find "${DEST}" -type f -exec chmod 0644 {} +
chmod 0755 "${DEST}/src/bin/forge-ref" "${DEST}/Makefile" || true
find "${DEST}/scripts" -type f -name '*.sh' -exec chmod 0755 {} + 2>/dev/null || true
find "${DEST}" -exec touch -h -d '@1700000000' {} +
ARCHIVE="${OUT_DIR}/${NAME}-${VERSION}.tar.gz"
tar --sort=name --owner=0 --group=0 --numeric-owner \
  --mtime='@1700000000' \
  -C "${STAGE}" -cf - "${NAME}-${VERSION}" | gzip -n > "${ARCHIVE}"

log "wrote ${ARCHIVE}"
printf '%s\n' "${ARCHIVE}"
