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

if grep -q "null" <<<"$(yq eval '.project.render' "${QUARTO_YML}")"; then
  # No render targets: rebuild the default input set minus CHANGELOG.md.
  # An exclusion-only list would render nothing, so we list includes explicitly.
  mapfile -t INPUTS < <(printf '%s\n' "${INPUT_FILES}" | sed '/^$/d')
  ROOT=$(cd "${PROJECT_DIR}" && pwd)
  RENDER=()
  for f in "${INPUTS[@]}"; do
    rel=${f#"${ROOT}/"}
    if [ "${rel}" = "CHANGELOG.md" ]; then
      continue
    fi
    RENDER+=("${rel}")
  done
  # Only write render targets when inputs were detected; an empty list
  # would render nothing, so leave _quarto.yml untouched in that case.
  if [ "${#RENDER[@]}" -gt 0 ]; then
    # The names go through the environment, because a file name can hold quotes.
    LIST="$(printf '%s\n' "${RENDER[@]}")" yq eval -i '.project.render = (strenv(LIST) | split("\n"))' "${QUARTO_YML}"
  else
    echo "No inputs were detected; leaving render targets unchanged."
  fi
else
  # Render targets already defined: append the exclusion if not present.
  if ! grep -q "!CHANGELOG.md" <<<"$(yq eval '.project.render[] | select(. == "!CHANGELOG.md")' "${QUARTO_YML}")"; then
    yq eval '.project.render += ["!CHANGELOG.md"]' -i "${QUARTO_YML}"
  fi
fi

echo "Render targets after CHANGELOG.md exclusion:"
cat "${QUARTO_YML}"
