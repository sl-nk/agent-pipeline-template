---
name: business-feature
description: Use when implementing or reviewing functionality that carries a business rule - plans, prices, limits, entitlements, trials, subscriptions, invoices, commissions, refunds, downgrade, referral or promotional offers.
---

# Business functionality

Code that decides who gets what and who pays how much. Mistakes here cost money or trust, so the rule comes from the
documents, lives in one place and is tested with the real numbers.

## Before coding
1. Find the rule: `08` first, then `02` §3–4, then `00`. Write its source in the PR.
2. Missing or ambiguous? Do not choose silently. Use the most conservative value, read it from configuration, add it to
   "Provisional rules" in `08`, and name it in your report.
3. If the rule affects money already paid or data already stored, state what happens to existing customers.

## Entitlements
- One catalogue: plan → keys → values, matching `02` §3. Interface, API and jobs read the same catalogue.
- Code asks "may this customer do X?", never "is this customer on plan Pro?".
- Enforcement is on the server. The interface only explains and offers the upgrade.
- A refusal returns a stable code, the limit, the current usage and the plan that would unlock it.
- Check a limit in the same transaction as the insert: two parallel requests must not both pass.
- A customer has exactly one current plan, whatever its source (web, app store, trial, campaign). One function changes it.

## Payments
- A provider sits behind an adapter; the `fake` covers success, failure, delay and duplicates.
- The provider's webhook, verified by signature, is the truth; the browser redirect is not.
- Webhooks arrive twice and out of order: store the event id, make handling idempotent, compare versions or dates.
- Money is an integer in minor units with a currency. Prices come from the catalogue on the server, never from the client.
- Every change of plan or money is audited: who, when, from what, to what, why.
- Test or `fake` mode everywhere until the owner approves real payments.

## Trials, downgrades, cancellations
- Trial: once per the unit defined in `02`; what happens on the last day is tested by moving the clock.
- Downgrade: excess data becomes read-only or archived by a visible rule. It is never deleted.
- Cancellation: access until the paid period ends, unless `08` says otherwise. The way out is as easy as the way in.

## Tests that must exist
- The table from `02` as test data: each plan × each key.
- One below the limit, at the limit, one above; two requests at once.
- Webhook twice, out of order, with a wrong signature.
- Month end, 29 February, daylight-saving change, time zone of the customer.
- Another customer's subscription or invoice is not reachable.
