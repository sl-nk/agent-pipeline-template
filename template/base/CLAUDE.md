# CLAUDE.md — permanent rules for coding sessions in __PROJECT_NAME__

Talk to the owner in __OWNER_LANGUAGE__. Code, commits, PRs and documents are in English.

## Source of truth
- The plan lives in `docs/plan/`. `docs/plan/08-owner-decisions.md` overrides every other document.
- For a work package (WP) read **only** `docs/plan/wp/<PHASE>-WPNN.md` and the last 30 lines of `docs/plan/progress.md`.
  Open the large documents (00–07) only at the exact section the WP file points to, never in full.
- For wide searches in the code use an `Explore` subagent and ask for the conclusion only, so your context stays small.

## Which skill for which stage
| Stage | Skill | Produces |
|---|---|---|
| Idea, audience, money | `business-discovery` | `00-business-model.md` |
| What the product does | `product-spec` | `02-product-spec.md` |
| How it is built | `technical-plan` | `01`, `03`, `04`, `05`, `07` |
| Phases and work packages | `plan-phase` | `06`, `09`, `wp/*`, GitHub issues |
| Plans, limits, payments, trials | `business-feature` | rules used while implementing |
| One work package | `implement-wp` | one merged PR |
| A whole phase | `orchestrate-phase` | all WPs of the phase |
| End of a phase | `close-phase` | validated decisions, next phase ready |

No product code before `00` and `02` are approved by the owner, unless the owner explicitly asks for a spike.

## Workflow
- One WP = one branch `wp/fN-wpNN-<slug>` from an up-to-date `origin/main` + one PR. PR title: `FN-WPNN: <title>`.
- The WP's issue: `gh issue list --search "FN-WPNN in:title" --state all`; the PR description contains `Closes #<nr>`.
- Never push directly to `main`; never force-push a branch that is not your WP's.
- Do not start a WP whose dependencies are not in `main` (`git log origin/main`, `progress.md`).
- Review fixes go in the same branch, not in a new PR.
- The same PR updates the WP's row in `docs/plan/progress.md` and adds a "Journal" entry.

## Quality (required before a PR)
- Run `bash scripts/ci/check.sh` locally; everything green. No new tests means no WP.
- Existing behaviour stays identical unless the WP asks for a change: existing tests are the contract.
- Database migrations are forward-only (expand/contract). Never edit a migration that is already in `main`.
- Third parties are called only through adapters that have a `fake` implementation for tests and development.
- A new endpoint needs input validation, a contract entry and an authorization test (who may *not* call it).
- Data that belongs to a customer is always read through one scoped access layer; sensitive actions are audited.

__MERGE_RULES__

## Real stops (the only ones)
- **Accounts, payments, terms:** if a step needs a new account, a paid plan, accepted terms or a token you do not have,
  do **not** do it. Add it to `docs/plan/owner-accounts.md` (which account, which token, where it goes), make the code
  work without it (`fake` adapter or optional variable) and **continue**.
- **Costs:** do not introduce a service that costs money or asks for a card before the phase in which the owner approved it.
- **Unclear or contradictory WP:** do not invent. Take the most conservative option compatible with the plan, record it
  in the PR and in `progress.md` ("Decisions taken by agents" or "Open blockers"), and continue.
- **Business rules** (prices, limits, legal texts) are never invented: they are questions for the owner.
- **Destructive actions** on a server or database: verified backup first, then check the target.

## Prohibitions
- No secrets in the repository (keys, passwords, private DSNs, `user@IP`). Use `.env.example` with empty values and
  GitHub Environments.
- No fake data shown to users; seeds use synthetic data only (`@example.test`).
- Never run a generic `pkill`/`killall`: stop only the processes you started, by PID.
- Do not change `runs-on`, the name or the conditions of an existing CI check without the owner's decision.

## Project style
- UI texts: __UI_LANGUAGES__, through one i18n layer. Commits: Conventional Commits.
- Read a library's documentation for the version in the lockfile, not from memory.
