---
name: business-discovery
description: Use when a product idea, a new customer segment, an offer or pricing is being discussed and docs/plan/00-business-model.md is missing, still a draft, or has to change. Runs the brainstorming conversation with the owner and writes the business model.
---

# Business discovery

Turn an idea into a business model the owner recognises as their own. The output is `docs/plan/00-business-model.md`.

If `superpowers:brainstorming` is available, use it for the conversation; this skill says what to cover and where it is
written. Its design document for this topic is `00-business-model.md`.

## Before the first question
Read what exists: `00`, `08`, notes or links the owner gave, existing code if any. Never ask what is already answered.

## The conversation
One question at a time, in the owner's language, built on their last answer. Get them describing before you offer options.
Once you know why they want it, bring concrete proposals they can correct. Cover, in whatever order the talk goes:

1. **Problem:** the last time someone had it. What did they do, what did it cost them?
2. **Who pays and who uses:** often different people. Name real examples.
3. **Offers:** what is free, what is paid, the billing unit, why someone moves up a level. For each paid offer ask:
   "What happens on the day they decide to pay?" No answer means the offer is not ready.
4. **Price:** the owner's number, or 2–3 options with the reasoning and comparable prices, with source and date.
5. **Alternatives:** including "a spreadsheet" and "nothing".
6. **First customers:** how the first ten arrive, without advertising.
7. **Launch order:** the smallest offer that is useful alone. What must exist before the first payment?
8. **Exclusions and anti-goals:** what they do not want to build, run or be responsible for.
9. **Constraints:** budget, time, people, law, services that cost money.

Challenge politely: a market of "everyone", five offers at launch, a marketplace with no answer to which side comes first,
a price below its own running cost. Say what worries you and what you would do instead, then accept their decision.

## Writing it
- Mark each statement **[O]** owner said it, **[P]** your proposal, **[A]** assumption. Never turn a [P] into an [O].
- Market facts need a link and a date. If you could not check it, it is an [A].
- §9 lists the 3–5 assumptions that would sink the business, each with the cheapest test, ideally one without code.
- Decisions the owner makes in the conversation also go to `08-owner-decisions.md`.

## Done when
- The owner has read a summary of at most 300 words and corrected it.
- §10 has no question that blocks the first launch.
- The owner said it is approved. Then set the status in `00` and `progress.md`, commit, and continue with `product-spec`.
