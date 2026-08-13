#!/usr/bin/env bash
set -euo pipefail

report_path="${RUNNER_TEMP:-/tmp}/secchi-report.md"
secchi_spec="${INPUT_SECCHI_SPEC:-secchi}"

cmd=(uvx --from "$secchi_spec" secchi report --format md --output "$report_path")

if [[ -n "${INPUT_PROJECT:-}" ]]; then
  cmd+=(--project "$INPUT_PROJECT")
  if [[ -n "${INPUT_CONFIG:-}" ]]; then
    cmd+=(--config "$INPUT_CONFIG")
  fi
else
  if [[ -z "${INPUT_PACKAGE:-}" ]]; then
    echo "::error::Provide either the 'package' input or the 'project' input." >&2
    exit 2
  fi
  cmd+=("$INPUT_PACKAGE")
  if [[ -n "${INPUT_REGISTRY:-}" ]]; then
    cmd+=(--registry "$INPUT_REGISTRY")
  fi
fi

if [[ "${INPUT_NO_CACHE:-false}" == "true" ]]; then
  cmd+=(--no-cache)
elif [[ "${INPUT_SECURITY_NO_CACHE:-false}" == "true" ]]; then
  cmd+=(--security-no-cache)
fi

"${cmd[@]}"

echo "report-path=$report_path" >> "$GITHUB_OUTPUT"
