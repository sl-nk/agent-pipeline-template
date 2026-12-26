---
name: close-phase
description: Use when all work packages of a phase are merged or blocked and the phase has to be validated - Definition of Done, decisions taken by agents, business results, lessons - before the next phase is planned.
---

# Close a phase

1. **Definition of Done (`05` §6):** check each line with a command or a link. Unchecked stays unchecked, with the reason.
2. **Decisions taken by agents:** read each one in `progress.md` against the plan *and the code*. Sort:
   - correct → "Agent decisions, validated" in `08`, one line;
   - to change → an item in the first WP of the next phase;
   - business rule → a question for the owner, with a recommendation.
3. **Business check:** walk through each offer delivered in this phase as a customer: sign up, use it, reach the limit, pay,
   leave. Compare with `00` and `02`. Report the success metric honestly, including "not measurable yet" and why.
4. **Assumptions:** update `00` §9 with what was learned. If one proved wrong, discuss it before planning more features.
5. **Lessons:** something that cost time twice becomes one rule in `09`, or better, a check in `scripts/ci/checks.d/`.
6. **Archive:** shorten the phase's journal entries; the full text stays in git history.
7. **Owner:** at most 5 questions, most blocking first. Then ask whether the phase is closed.
8. After the yes: mark it, then `plan-phase` for the next one.
