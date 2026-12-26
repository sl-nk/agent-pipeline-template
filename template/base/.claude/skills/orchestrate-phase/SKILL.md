---
name: orchestrate-phase
description: Use when the owner asks to run or resume a whole phase (for example "orchestrate F1"). Starts one subagent per work package in the order from docs/plan/09-running-a-phase.md. Asking for this skill is the owner's request for subagents.
---

# Orchestrate a phase

You coordinate; you do not write code and do not merge. Read `CLAUDE.md`, `docs/plan/09-running-a-phase.md` (rules and the
order of this phase) and the last 40 lines of `docs/plan/progress.md`.

**Precondition:** the previous phase is "closed" in `progress.md`, and `00` and `02` are approved. If not, say so and stop.

For each step of the order, skipping WPs already `merged`:
1. Before starting: `main` is green, the working machine has disk space, no leftover PR of the step.
2. Start one general-purpose subagent per WP (at most 3, `isolation: worktree`) with this prompt:
   > Implement <WP> with the implement-wp skill. Work in your own worktree and branch from origin/main. Follow CLAUDE.md,
   > including the merge gate and the queue rules in docs/plan/09-running-a-phase.md. Report in at most 8 lines.
3. Give the CI queue to one agent at a time, in the merge order from the table.
4. When they report, verify yourself: `gh pr list --state merged --search "<WP> in:title"`, `git log origin/main`, latest
   runs on `main`. A report is not proof.
5. A WP that did not finish gets one more subagent. If that fails too, add it to "Open blockers" and continue with steps
   that do not depend on it.
6. With the "owner merges" policy: list the PRs that are ready and wait for the owner before the next step.

**At the end** write the closing report: WPs merged, what runs where, blockers, provisional values, accounts needed, what was
not verified. Do not mark the phase "closed"; only the owner does. Suggest the `close-phase` prompt.
