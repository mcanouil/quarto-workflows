#!/usr/bin/env bash

# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# Runs the CHANGELOG.md exclusion against copies of the formats fixture and
# checks the render list it writes.

set -euo pipefail

HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
SCRIPT="${HERE}/../../.github/workflows/assets/exclude-changelog.sh"

WORK=$(mktemp -d)
trap 'rm -rf "${WORK}"' EXIT

FAILURES=0

# Makes a fresh copy of the fixture in PROJECT, with a CHANGELOG.md and a file
# name that holds a quote. Windows cannot check out such a name, so the test
# creates it here.
new_project() {
  PROJECT="${WORK}/$1"
  cp -R "${HERE}/../formats" "${PROJECT}"
  echo "# Changelog" >"${PROJECT}/CHANGELOG.md"
  printf -- '---\ntitle: "Quoted name"\n---\n' >"${PROJECT}/a\"b.qmd"
}

inputs() {
  find "${PROJECT}" -name '*.qmd' -o -name CHANGELOG.md | LC_ALL=C sort
}

# Runs the script, then compares the render list with the expected one.
check() {
  local label=$1 expected=$2 files=$3 actual
  if ! PROJECT_DIR="${PROJECT}" INPUT_FILES="${files}" "${SCRIPT}" >/dev/null; then
    actual="script failed"
  elif ! actual=$(yq eval '.project.render' "${PROJECT}/_quarto.yml" -o=json -I=0); then
    actual="invalid _quarto.yml"
  fi
  if [ "${actual}" = "${expected}" ]; then
    echo "PASS ${label}: ${actual}"
  else
    echo "FAIL ${label}: expected ${expected}, got ${actual}"
    FAILURES=$((FAILURES + 1))
  fi
}

DEFAULT_LIST='["a\"b.qmd","index.qmd","slides.qmd","sub/deep/deep.qmd","sub/page.qmd"]'

new_project no-render-list
check "no render list" "${DEFAULT_LIST}" "$(inputs)"

new_project render-list
yq eval -i '.project.render = ["*.qmd"]' "${PROJECT}/_quarto.yml"
check "render list" '["*.qmd","!CHANGELOG.md"]' "$(inputs)"
check "render list, second run" '["*.qmd","!CHANGELOG.md"]' "$(inputs)"

new_project null-in-name
yq eval -i '.project.render = ["null.qmd"]' "${PROJECT}/_quarto.yml"
check "render list with null in a name" '["null.qmd","!CHANGELOG.md"]' "$(inputs)"

new_project no-inputs
check "no inputs" 'null' ""

new_project no-changelog
rm "${PROJECT}/CHANGELOG.md"
check "no CHANGELOG.md" 'null' "$(inputs)"

if [ "${FAILURES}" -gt 0 ]; then
  echo "${FAILURES} test(s) failed."
  exit 1
fi
echo "All tests passed."
