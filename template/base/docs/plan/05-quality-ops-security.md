# 05 — Quality, operations and security

## 1. Test strategy
| Level | Tool | What it must catch | Runs when |
|---|---|---|---|

Mandatory suites: authorization and isolation (customer A never sees customer B), billing (webhook twice, out of order,
failed payment), concurrency where two people can take the same thing.

## 2. CI/CD and environments
| Environment | Where | Data | Deployed by |
|---|---|---|---|

## 3. Security
| Threat | Mitigation | Test or check |
|---|---|---|

## 4. Privacy
<!-- Data collected, purpose, retention, export, deletion. -->

## 5. Operations
<!-- Service targets, logs, alerts, backups **with a restore test**, runbooks. -->

## 6. Definition of Done per phase
**Every phase**
- [ ] All WPs merged, `main` green, no test disabled
- [ ] Deployed to staging from the pipeline, smoke test passed
- [ ] Backup restored successfully at least once in this phase
- [ ] Business rules of the phase covered by tests with the numbers from `02`
- [ ] Open blockers and provisional rules listed for the owner
