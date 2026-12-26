
## Module: TypeScript monorepo
- pnpm workspaces + Turborepo: applications in `apps/*`, shared code in `packages/*` (`@__PROJECT_SLUG__/<name>`).
- TypeScript strict. Every package has `lint`, `typecheck` and `test` scripts; `scripts/ci/checks.d/40-node.sh` runs them.
- Contracts (validation schemas and types) live in one shared package used by server and clients.
- A test that reads files of another package declares them as `inputs` in `turbo.json`, otherwise Turbo replays an old result.
- Dependency updates come from Renovate PRs (`renovate.json`); a security override gets a comment with the reason and when it goes.
