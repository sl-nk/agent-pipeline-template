#!/usr/bin/env bash
# Runs every script in scripts/ci/checks.d/ in order; locally and in CI (job `checks`). Fails if any of them fails.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.." || exit 1
failed=""
for script in scripts/ci/checks.d/*.sh; do
  echo "== $(basename "$script" .sh)"
  bash "$script" || failed="$failed $(basename "$script" .sh)"
done
if [ -n "$failed" ]; then echo "FAILED:$failed" >&2; exit 1; fi
echo "All checks passed."
