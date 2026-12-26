# Plan — __PROJECT_NAME__

From the business idea to the prompts that run the coding sessions.

| File | Content | Written by |
|---|---|---|
| `00-business-model.md` | Problem, customers, offers, prices, launch order, scope | `business-discovery` |
| `01-code-inventory.md` | Audit of existing code (skip for a new product) | `technical-plan` |
| `02-product-spec.md` | Personas, epics, entitlements, business rules, gaps, KPIs | `product-spec` |
| `03-integrations-compliance.md` | Third parties: options, costs, legal constraints | `technical-plan` |
| `04-architecture.md` | Architecture decisions, data model, non-functional requirements | `technical-plan` |
| `05-quality-ops-security.md` | Testing, CI/CD, security, privacy, operations, Definition of Done | `technical-plan` |
| `06-phases.md` | **Execution document:** conflicts resolved, phases, work packages, risks | `plan-phase` |
| `07-third-parties.md` | Short list of suppliers and the owner's non-technical checklist | `technical-plan` |
| `08-owner-decisions.md` | **Owner decisions. They override everything else.** | everyone, on the owner's word |
| `09-running-a-phase.md` | Orchestrator prompt, rules, order of the WPs | `plan-phase` |
| `owner-accounts.md` | Accounts, tokens and payments only the owner can provide | agents add, owner resolves |
| `progress.md` | State of every WP, decisions, blockers, journal | `implement-wp` |
| `wp/` | One short file per work package | `plan-phase` |

**Reading order.** Owner: `08` → `00` → `06` §1 → `07`. New engineer: `08` → `00` → `04` → `05` → current phase.
Coding agent: only its WP file, the end of `progress.md`, and the sections the WP points to.

**Changing the plan.** Scope or architecture changes go into the plan first (or an ADR in `docs/adr/`), then into code.
