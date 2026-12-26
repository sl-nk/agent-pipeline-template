# Moving to another account or computer

## What moves by itself
Everything in a project's repository: rules, skills, plan, progress, automation. A new agent continues from `progress.md`.

## What you do again
| What | How |
|---|---|
| Tools, plugins, skills | `./setup.sh`, with the same `--with` groups |
| Claude login, connectors (Figma, Drive…), account plugins | sign in and connect again in the new account |
| GitHub login | `gh auth login` |
| Sentry, stores, other services | their own login |

## What you move yourself, safely
| What | Where it usually is |
|---|---|
| Keys, signing certificates, backup keys | `~/<project>-secrets/`: copy with a password manager or an encrypted disk, never by e-mail or chat |
| SSH aliases | `~/.ssh/config`, see the project's `docs/runbooks/server-access.md` |
| Claude's memory about a project | `~/.claude/projects/<folder>/memory/`: read it first, it can hold personal data. Better: move what matters into the project's documents |

## Another GitHub account
1. In the old account: repository **Settings → Transfer ownership**, or add the new account as a collaborator.
2. Secrets of a GitHub Environment cannot be read back. In the project: `bash scripts/repo/secrets.sh check staging` lists
   the names; set them again from your own copy. Do **not** run `generate` for a server that already has data: the
   database keeps its old password.
3. Set the repository variables again (`gh variable list` in the old one shows them) and register the self-hosted runner.
4. Run `bash scripts/repo/protect-main.sh` and check that a deploy passes.

## Giving it to someone else
Give access to this template, not to your project. Before that run `./scripts/check-leaks.sh` with your own deny-list.
