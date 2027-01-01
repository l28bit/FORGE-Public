#!/usr/bin/env bash
# Select a unique forge-ref RPM artifact using package metadata.
# Checkout paths may contain arbitrary directory names, including "src".

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib.sh
source "${SCRIPT_DIR}/lib.sh"

usage() {
  die "usage: select-rpm-artifact.sh <rpm-dir> <version> [binary|source]"
}

RPM_DIR="${1:-}"
VERSION="${2:-}"
KIND="${3:-binary}"

[[ -n "${RPM_DIR}" && -n "${VERSION}" ]] || usage
[[ "${KIND}" == "binary" || "${KIND}" == "source" ]] || usage
[[ -d "${RPM_DIR}" ]] || die "RPM artifact directory does not exist: ${RPM_DIR}"
need_cmd rpm

mapfile -t CANDIDATES < <(find "${RPM_DIR}" -maxdepth 1 -type f -name "forge-ref-${VERSION}-*.rpm" | LC_ALL=C sort)

if [[ "${#CANDIDATES[@]}" -eq 0 ]]; then
  die "no RPM artifacts found for forge-ref ${VERSION} in ${RPM_DIR}"
fi

SELECTED=()
REJECTED_SOURCE=()
REJECTED_BINARY=()

for candidate in "${CANDIDATES[@]}"; do
  name="$(rpm -qp --qf '%{NAME}' "${candidate}" 2>/dev/null)" || die "unreadable RPM artifact: ${candidate}"
  sourcerpm="$(rpm -qp --qf '%{SOURCERPM}' "${candidate}" 2>/dev/null)" || die "unable to read RPM metadata: ${candidate}"
  sourcepackage="$(rpm -qp --qf '%{SOURCEPACKAGE}' "${candidate}" 2>/dev/null)" || die "unable to read RPM source-package metadata: ${candidate}"
  [[ "${name}" == "forge-ref" ]] || die "unexpected RPM name '${name}' in ${candidate}"

  is_source=0
  if [[ "${sourcepackage}" == "1" ]]; then
    is_source=1
  elif [[ "${sourcerpm}" == "(none)" || -z "${sourcerpm}" ]]; then
    is_source=1
  fi

  filename="$(basename "${candidate}")"
  if [[ "${is_source}" -eq 1 && "${filename}" != *.src.rpm ]]; then
    die "RPM metadata classifies ${candidate} as a source package, but the filename is not a .src.rpm"
  fi
  if [[ "${is_source}" -eq 0 && "${filename}" == *.src.rpm ]]; then
    die "filename ${candidate} looks like a source RPM, but metadata identifies a binary package"
  fi

  if [[ "${KIND}" == "source" ]]; then
    if [[ "${is_source}" -eq 1 ]]; then
      SELECTED+=("${candidate}")
    else
      REJECTED_BINARY+=("${candidate}")
    fi
  else
    if [[ "${is_source}" -eq 0 ]]; then
      SELECTED+=("${candidate}")
    else
      REJECTED_SOURCE+=("${candidate}")
    fi
  fi
done

if [[ "${#SELECTED[@]}" -eq 0 ]]; then
  if [[ "${KIND}" == "binary" ]]; then
    die "no binary RPM found for forge-ref ${VERSION} in ${RPM_DIR}; excluded source RPMs: ${REJECTED_SOURCE[*]:-none}"
  fi
  die "no source RPM found for forge-ref ${VERSION} in ${RPM_DIR}; excluded binary RPMs: ${REJECTED_BINARY[*]:-none}"
fi

if [[ "${#SELECTED[@]}" -gt 1 ]]; then
  die "ambiguous ${KIND} RPM selection for forge-ref ${VERSION} in ${RPM_DIR}: ${SELECTED[*]}"
fi

printf '%s\n' "${SELECTED[0]}"
