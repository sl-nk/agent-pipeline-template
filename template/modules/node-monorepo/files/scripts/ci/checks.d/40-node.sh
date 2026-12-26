#!/usr/bin/env bash
# Lint, types, tests and known vulnerabilities of the workspace.
set -euo pipefail
if [ -z "$(find apps packages -maxdepth 2 -name package.json 2>/dev/null)" ]; then echo "  no packages yet"; exit 0; fi
if [ -n "${CI:-}" ]; then pnpm install --frozen-lockfile; else pnpm install; fi
pnpm turbo run lint typecheck test
pnpm audit --prod --audit-level high
