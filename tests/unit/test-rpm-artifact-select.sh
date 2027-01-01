#!/usr/bin/env bash
# Regression coverage for RPM artifact selection across hostile checkout paths.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "${SCRIPT_DIR}/../.." && pwd)"
SELECT="${ROOT}/scripts/select-rpm-artifact.sh"

fail() {
  echo "FAILED $*" >&2
  exit 1
}

pass() {
  echo "PASSED $*"
}

command -v rpm >/dev/null 2>&1 || {
  echo "SKIPPED rpm artifact selection tests; rpm is not installed"
  exit 0
}

if [[ ! -d "${ROOT}/dist/rpm" ]] || ! ls "${ROOT}/dist/rpm"/forge-ref-1.0.0-*.rpm >/dev/null 2>&1; then
  "${ROOT}/scripts/build-rpm.sh" 1.0.0 1.1.0 >/dev/null
fi

WORKDIR="$(mktemp -d /var/tmp/forge-rpm-select.XXXXXX)"
cleanup() { rm -rf "${WORKDIR}"; }
trap cleanup EXIT

copy_artifacts() {
  local dest="$1"
  mkdir -p "${dest}/dist/rpm"
  cp -f "${ROOT}/dist/rpm/"forge-ref-1.0.0-*.rpm "${dest}/dist/rpm/"
  cp -f "${ROOT}/dist/rpm/"forge-ref-1.1.0-*.rpm "${dest}/dist/rpm/"
}

assert_binary() {
  local checkout="$1"
  local version="$2"
  local selected
  selected="$("${SELECT}" "${checkout}/dist/rpm" "${version}" binary)" \
    || fail "binary selection failed for ${checkout} ${version}"
  [[ -f "${selected}" ]] || fail "selected binary RPM does not exist: ${selected}"
  [[ "${selected}" == *.src.rpm ]] && fail "binary selection returned a source RPM: ${selected}"
  [[ "$(basename "${selected}")" == "forge-ref-${version}-1.noarch.rpm" ]] \
    || fail "unexpected binary RPM selected: ${selected}"
  local sourcerpm sourcepackage
  sourcerpm="$(rpm -qp --qf '%{SOURCERPM}' "${selected}")"
  sourcepackage="$(rpm -qp --qf '%{SOURCEPACKAGE}' "${selected}")"
  [[ "${sourcepackage}" != "1" ]] || fail "selected artifact is a source RPM according to metadata: ${selected}"
  [[ "${sourcerpm}" != "(none)" && -n "${sourcerpm}" ]] \
    || fail "selected artifact is not a binary RPM according to metadata: ${selected}"
}

assert_source() {
  local checkout="$1"
  local version="$2"
  local selected
  selected="$("${SELECT}" "${checkout}/dist/rpm" "${version}" source)" \
    || fail "source selection failed for ${checkout} ${version}"
  [[ "${selected}" == *.src.rpm ]] || fail "source selection did not return a .src.rpm: ${selected}"
  local sourcerpm sourcepackage
  sourcerpm="$(rpm -qp --qf '%{SOURCERPM}' "${selected}")"
  sourcepackage="$(rpm -qp --qf '%{SOURCEPACKAGE}' "${selected}")"
  [[ "${sourcepackage}" == "1" ]] || fail "selected source RPM is not a source package according to metadata: ${selected}"
  [[ "${sourcerpm}" == "(none)" || -z "${sourcerpm}" ]] \
    || fail "selected source RPM has binary metadata: ${selected}"
}

PATHS=(
  "${WORKDIR}/src"
  "${WORKDIR}/source"
  "${WORKDIR}/Spaces In Path"
  "${WORKDIR}/nested/src/source/deep checkout"
)

for checkout in "${PATHS[@]}"; do
  copy_artifacts "${checkout}"
  assert_binary "${checkout}" "1.0.0"
  assert_binary "${checkout}" "1.1.0"
  assert_source "${checkout}" "1.0.0"
  assert_source "${checkout}" "1.1.0"
  pass "path-selection ${checkout}"
done

MISSING="${WORKDIR}/missing/dist/rpm"
mkdir -p "${MISSING}"
if "${SELECT}" "${MISSING}" "1.0.0" binary >/tmp/forge-rpm-select-missing.out 2>/tmp/forge-rpm-select-missing.err; then
  fail "missing artifacts unexpectedly succeeded"
fi
grep -q "no RPM artifacts found" /tmp/forge-rpm-select-missing.err \
  || fail "missing artifacts did not produce an actionable diagnostic"
pass "missing-artifacts-diagnostic"

AMBIG="${WORKDIR}/ambiguous"
copy_artifacts "${AMBIG}"
cp -f "${AMBIG}/dist/rpm/forge-ref-1.0.0-1.noarch.rpm" "${AMBIG}/dist/rpm/forge-ref-1.0.0-2.noarch.rpm"
if "${SELECT}" "${AMBIG}/dist/rpm" "1.0.0" binary >/tmp/forge-rpm-select-ambig.out 2>/tmp/forge-rpm-select-ambig.err; then
  fail "ambiguous binary selection unexpectedly succeeded"
fi
grep -q "ambiguous binary RPM selection" /tmp/forge-rpm-select-ambig.err \
  || fail "ambiguous selection did not fail safely"
pass "ambiguous-selection"

SOURCE_ONLY="${WORKDIR}/source-only"
mkdir -p "${SOURCE_ONLY}/dist/rpm"
cp -f "${ROOT}/dist/rpm/forge-ref-1.0.0-1.src.rpm" "${SOURCE_ONLY}/dist/rpm/"
if "${SELECT}" "${SOURCE_ONLY}/dist/rpm" "1.0.0" binary >/tmp/forge-rpm-select-srconly.out 2>/tmp/forge-rpm-select-srconly.err; then
  fail "source-only directory unexpectedly selected a binary RPM"
fi
grep -q "no binary RPM found" /tmp/forge-rpm-select-srconly.err \
  || fail "source-only directory did not report binary exclusion"
pass "source-rpm-excluded"

echo "RPM_SELECT_TESTS_PASSED"
