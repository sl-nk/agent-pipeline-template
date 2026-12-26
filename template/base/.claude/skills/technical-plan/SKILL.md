---
name: technical-plan
description: Use when an approved product specification needs its technical plan - audit of existing code, architecture decisions, third-party choices, compliance, testing, security and operations. Writes docs/plan 01, 03, 04, 05 and 07.
---

# Technical plan

Input: approved `00`, `02`, `08`. Output: `01` (only if code exists), `03`, `04`, `05`, `07`.

## Steps
1. **Inventory (`01`):** compare the real code with `02`. Open the files; a screen with hard-coded data counts as missing.
2. **Integrations (`03`):** 2–3 options per need with cost, limits and data location, from current official pages. Prefer
   free or self-hosted until the phase that earns money. Each one gets an adapter and a `fake`.
3. **Architecture (`04`):** start with the simplest shape that supports the *next two* phases: usually a modular monolith,
   one relational database, one background worker. Record rejected alternatives. Decide early what is expensive to change
   later: tenancy, authorization, identifiers, money and time representation, migrations.
4. **Quality and operations (`05`):** the mandatory suites, the environments, the Definition of Done per phase.
5. **Third parties (`07`):** the short list the owner acts on.
6. **Conflicts:** compare the documents with each other and with `08`. List contradictions in `06` §2 with a resolution.

## Defaults that prevented problems
- Money in integer minor units with its currency; time stored in UTC, business days computed in the customer's time zone.
- One access layer for customer data, plus a test matrix route × role × customer that fails for an unlisted route.
- The application connects with a database role that cannot change the schema.
- No network call and no second connection inside a database transaction.
- Backups are encrypted, copied off the server and **restored** on a schedule. An untested backup does not count.
- Versions of databases and tools pinned in one file.

## Done when
A WP can be written for every epic of the first two phases without a new architectural question. Ask the owner to approve
costs and anything hard to reverse; the rest is your call, recorded in `04`. Continue with `plan-phase`.
