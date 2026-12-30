#!/usr/bin/env bash

# @license MIT
# @copyright 2026 Mickaël Canouil
# @author Mickaël Canouil

# Keeps CHANGELOG.md out of the render of a Quarto project.
# PROJECT_DIR is the project directory.
# INPUT_FILES holds the inputs of the project, one absolute path on each line.

set -euo pipefail

QUARTO_YML="${PROJECT_DIR}/_quarto.yml"
if [ ! -f "${PROJECT_DIR}/CHANGELOG.md" ]; then
  echo "No CHANGELOG.md in ${PROJECT_DIR}, nothing to exclude."
  exit 0
fi
if [ ! -f "${QUARTO_YML}" ]; then
  echo "No ${QUARTO_YML}, nothing to exclude."
  exit 0
fi

if [ "$(yq eval '.project.render == null' "${QUARTO_YML}")" = "true" ]; then
  # No render targets: rebuild the default input set minus CHANGELOG.md.
  # An exclusion-only list would render nothing, so we list includes explicitly.
  ROOT=$(cd "${PROJECT_DIR}" && pwd)
  LIST=$(
    while IFS= read -r f; do
      rel=${f#"${ROOT}/"}
      if [ -n "${rel}" ] && [ "${rel}" != "CHANGELOG.md" ]; then
        printf '%s\n' "${rel}"
      fi
    done <<<"${INPUT_FILES}"
  )
  # Only write render targets when inputs were detected; an empty list
  # would render nothing, so leave _quarto.yml untouched in that case.
  if [ -n "${LIST}" ]; then
    # The names go through the environment, because a file name can hold quotes.
    LIST="${LIST}" yq eval -i '.project.render = (strenv(LIST) | split("\n"))' "${QUARTO_YML}"
  else
    echo "No inputs were detected; leaving render targets unchanged."
  fi
else
  # Render targets already defined: append the exclusion if not present.
  export EXCLUDE="!CHANGELOG.md"
  if ! yq eval -e '.project.render[] | select(. == strenv(EXCLUDE))' "${QUARTO_YML}" >/dev/null 2>&1; then
    yq eval -i '.project.render += [strenv(EXCLUDE)]' "${QUARTO_YML}"
  fi
fi

echo "Render targets after CHANGELOG.md exclusion:"
cat "${QUARTO_YML}"
