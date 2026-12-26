---
name: plan-phase
description: Use when a phase has to be split into work packages, or WP files, GitHub issues and the execution order must be prepared before coding sessions start. Writes docs/plan/06, 09 and wp/*.md.
---

# Plan a phase

Plan phases one at a time in detail. Later phases stay one table in `06`: they will change.

## Steps
1. **Read the code, not just the plan.** For each WP check what exists today and write it in "Minimum context" with
   `file:line`. A WP based on a wrong assumption costs a whole session.
2. **Split.** One WP = one session = one PR. Put first whatever others build on (shared schema, shared component). The first
   WP of a phase after F0 is hygiene: what `close-phase` decided to change. The last one is hardening and Definition of Done.
3. **Write each file** from `wp/_TEMPLATE.md`. The agent will read only this file, so exact values, names and exclusions go
   in. Acceptance criteria must be able to fail.
4. **Order.** Fill "Order — FN" in `09`: steps of at most 3 parallel WPs, which files they share, who merges first.
5. **Check coverage:** every epic of the phase has a WP; every business rule in `02` §4 used in the phase appears in an
   acceptance criterion; every provisional value has its number from `08`.
6. **Progress:** add the phase and its WP table to `progress.md`.
7. `bash scripts/ci/check.sh` (validates WP files against `progress.md`), PR, merge according to `CLAUDE.md`.
8. `bash scripts/plan/create-issues.sh FN` (use `--dry-run` first).

## Done when
A fresh agent could implement any WP of step 1 with only `CLAUDE.md`, its file and the end of `progress.md`.
