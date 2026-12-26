---
name: product-spec
description: Use when an approved business model has to become a product specification - personas, epics with acceptance criteria, the entitlements matrix, business rules for limits, trials, downgrades and payments, missing capabilities and KPIs. Writes docs/plan/02-product-spec.md.
---

# Product specification

Input: approved `00-business-model.md` and `08`. Output: `docs/plan/02-product-spec.md`. Precise enough that two engineers
would build the same behaviour.

## Steps
1. **Personas:** one per person who acts, including the internal operator. A job in the form "When … I want … so that …".
2. **Epics:** group by module, number `EP-NN`. Acceptance criteria are observable: numbers, times, who is refused.
   "Works well" and "easy to use" are not criteria.
3. **Entitlements:** every "includes" from `00` §3 becomes a row with a stable key (`vehicles.max`, `reports.monthly`).
   Each cell is a number, yes, or "—". If a cell needs a sentence, a rule is missing in §4.
4. **Business rules:** walk each customer through sign-up, reaching a limit, trial, upgrade, failed payment, downgrade,
   cancellation, deletion. Every situation gets one rule. Nothing the customer already has is silently deleted.
5. **What the model forgot:** for each offer ask who verifies, who supports, who abuses it, what the law requires, what
   happens when the other side does not show up. These are usually a third of the work.
6. **KPIs:** one north star per segment, and the metric that opens the next phase. Name the event that measures it.

## Rules
- A missing price, limit or legal text is a question for the owner with your recommendation. Ask in batches of at most 5,
  most blocking first. Unanswered ones get a provisional value in `08` "Provisional rules".
- Contradiction with `00`: stop, show both statements, let the owner choose, record it in `08`.
- Sizes are S/M/L. Do not promise dates here.

## Done when
Every offer has a column, every "includes" a row, every row an epic; the owner approved it; `progress.md` is updated.
Continue with `technical-plan`.
