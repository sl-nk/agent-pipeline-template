#!/usr/bin/env bash
# Shell scripts and workflows are valid. In CI a missing tool is a failure; locally it is a warning.
set -euo pipefail
missing() { if [ -n "${CI:-}" ]; then echo "  $1 is required in CI" >&2; exit 1; fi; echo "  $1 not installed: skipped"; }
files=$(git ls-files '*.sh')
if command -v shellcheck >/dev/null; then
  # shellcheck disable=SC2086
  [ -z "$files" ] || shellcheck -x -S warning $files
else missing shellcheck; fi
if command -v actionlint >/dev/null; then actionlint
elif command -v docker >/dev/null && docker info >/dev/null 2>&1; then
  docker run --rm -v "$PWD:/repo:ro" -w /repo rhysd/actionlint:1.7.12
else missing actionlint; fi
echo "  ok"
