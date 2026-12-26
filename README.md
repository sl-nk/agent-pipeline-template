# Agent pipeline template

A way of building products with Claude Code, from the first conversation about the business to code running on a server.
Machine setup, method, skills and automation in one place, with no data from any project that used it.

## Start
You need a Mac (or Linux), [Claude Code](https://claude.com/claude-code) with your own account, and a GitHub account.

```bash
git clone https://github.com/<owner>/agent-pipeline-template.git && cd agent-pipeline-template
```
```bash
./setup.sh
```
```bash
./new-project.sh
```

Open Claude Code in the new folder and write: *"Use the business-discovery skill. I want to talk about my idea."*

## The pipeline

```
 idea ─► business-discovery ─► product-spec ─► technical-plan ─► plan-phase ─► orchestrate-phase ─► close-phase
         who pays, for what,   epics, plans,   architecture,      work           one agent per          validate, learn,
         how much, in what     limits, rules,  suppliers,         packages,      package: code, tests,  plan the next
         order                 KPIs            quality            issues         review, merge, deploy  phase ──┐
                                                                     ▲                                          │
                                                                     └──────────────────────────────────────────┘
 owner:  approves business and product, answers questions, opens accounts, closes phases
```

`business-feature` applies whenever code touches plans, prices, limits, trials or payments. More: [how it works](docs/how-it-works.md).

## What a project gets

| Part | Content |
|---|---|
| Always | `CLAUDE.md` rules · 8 skills · planning documents · work package template · progress log · two CI checks · issue, branch-protection and secrets scripts |
| `node-monorepo` | pnpm + Turborepo + strict TypeScript + Renovate |
| `deploy-vps` | Kamal deploy to one server: scan, backup, migrations, smoke test, automatic rollback, monthly restore test |
| `mobile-expo` | Signed Android builds and releases, installation on Android and iPhone (free Apple account) |
| `mac-runner` | CI on your own Mac when Actions minutes are a problem |

## Commands

| Command | What it does |
|---|---|
| `./setup.sh --with all` | Every tool group: `node`, `vps`, `mobile`, `security` |
| `./setup.sh --check` | Lists what is missing, changes nothing |
| `./new-project.sh --help` | All options, including `--github <owner>` to create the private repository |
| `./tests/run.sh` | Tests of this template |
| `./scripts/check-leaks.sh` | Run before every push: no secrets, addresses, people or client names |

## Read next
- [How it works](docs/how-it-works.md): stages, roles, what the rules protect against
- [Moving to another account or computer](docs/moving-accounts.md)
- [Changing this template](docs/maintaining.md)
