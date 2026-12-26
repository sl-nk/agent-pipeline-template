---
name: implement-wp
description: Use when asked to implement one work package (for example "implement F1-WP03"). Takes it from the WP file to a reviewed pull request, following CLAUDE.md.
---

# Implement one work package

1. **Read only** `CLAUDE.md`, `docs/plan/wp/<WP>.md`, `tail -30 docs/plan/progress.md`, and the sections the WP names.
2. **Check it can start:** dependencies are in `origin/main`; no open PR for the same WP. Otherwise report and stop.
3. **Branch** from up-to-date `origin/main`: `wp/fN-wpNN-<slug>`, in your own worktree when WPs run in parallel.
4. **Tests from the acceptance criteria first**, then the code (`superpowers:test-driven-development` if available). For
   plans, limits or money also follow `business-feature`.
5. **Verify:** `bash scripts/ci/check.sh` and the WP's own commands. Look at the result as a user would when there is an
   interface. Read the output; do not assume.
6. **Self-review** against "Do not" and each acceptance criterion. Then an independent review of the diff with the WP file
   as the specification. Fix real findings; explain the rejected ones.
7. **Progress:** WP row, journal entry, decisions, blockers, `owner-accounts.md`. Same PR.
8. **Rebase, push, PR** titled `<WP>: <title>` with `Closes #<issue>`, then the merge gate in `CLAUDE.md`.
9. **Report in at most 8 lines:** PR, merged or not, deviations, provisional values, what was not verified, what the owner
   has to provide. Then stop; leave nothing running.

If the WP contradicts the code: take the conservative option, record it, continue. If it is impossible: record the blocker
with evidence and stop.
