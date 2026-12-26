# __PROJECT_NAME__

Built with a plan-first, agent-run pipeline. Start with [docs/plan/README.md](docs/plan/README.md); the rules for coding
sessions are in [CLAUDE.md](CLAUDE.md).

**Next step:** open Claude Code in this folder and write:

> Use the business-discovery skill. I want to talk about the idea for __PROJECT_NAME__.

| Command | What it does |
|---|---|
| `bash scripts/ci/check.sh` | Everything the `checks` job runs in CI |
| `bash scripts/plan/create-issues.sh F0 --dry-run` | Issues for a phase from its WP files |
| `bash scripts/repo/protect-main.sh` | Branch protection and merge settings |
| `bash scripts/repo/secrets.sh check staging` | Which secrets are missing (names only) |
