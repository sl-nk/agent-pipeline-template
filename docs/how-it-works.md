# How it works

## Three ideas
1. **The plan is the memory.** Chats end and contexts fill up; files in `docs/plan/` do not. Any agent on any account can
   continue from them.
2. **Small packages, fresh agents.** A work package holds everything its agent needs, so the agent reads three files, not
   three hundred. One package, one branch, one pull request.
3. **The owner decides what, agents decide how.** Prices, limits, legal texts, accounts and money belong to the owner.
   Whatever an agent had to assume is written down and validated at the end of the phase.

## Stages
| Stage | You say | You get | You approve |
|---|---|---|---|
| Business | "Use the business-discovery skill…" | customers, offers, prices, launch order, riskiest assumptions | yes |
| Product | "Use the product-spec skill" | epics with acceptance criteria, what each plan includes, rules for limits, trials and payments, KPIs | yes |
| Technical | "Use the technical-plan skill" | architecture, suppliers and costs, security, quality | costs and what is hard to reverse |
| Phase | "Use the plan-phase skill for F0" | work packages, issues, order | no |
| Build | "Use the orchestrate-phase skill for phase F0" | merged pull requests, a running staging version | only if you chose `--merge owner` |
| Close | "Use the close-phase skill" | what was delivered, what was assumed, questions for you | yes |

Use the strongest model for planning and closing, a mid-tier one for building: the thinking is already in the packages.

## Who merges
- `--merge agent` (default): after green CI and an independent automatic review, the agent merges. Fast, and the plan
  and tests must be good, because nobody else looks at each change.
- `--merge owner`: agents stop at "ready". Choose it when the product already has real users.

To switch later, replace the merge section in `CLAUDE.md` with the other file from `template/`.

## What the rules protect against
| Rule | What can go wrong without it |
|---|---|
| One pull request in CI at a time | Parallel ones share the runner and each rebase starts CI again |
| Migration number taken at rebase | Two agents pick the same number |
| No generic `pkill` | An agent stops the server another job is testing |
| Docs changes also wait for CI | A change goes in while its checks are still running |
| Never accept "skipped" instead of green | A skipped job looks fine and tests nothing |
| Restore test, not only backup | You find out that backups are unusable on the day you need one |
| Provisional values listed with a number | A temporary price quietly becomes permanent |
| Server only through an alias with a pinned key | A domain that changed hands leads to someone else's machine |

## Skills from other authors
Installed from their source, so they stay current and keep their licence: Superpowers (MIT), Anthropic's official plugins,
Trail of Bits security skills (CC-BY-SA-4.0), Archify (Apache-2.0), Sentry CLI. The lists are in `setup/`; edit them to
add your own. Plugins and skills can run code on your computer: add only sources you trust.
