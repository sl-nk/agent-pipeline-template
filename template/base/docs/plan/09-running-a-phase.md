# 09 — Running a phase

One chat per phase: the orchestrator. It starts one subagent with a fresh context per WP, so its own context stays small.

## What the owner does
1. New chat in the repository folder. A mid-tier model is enough: the WP files carry the design. Use the strongest model
   for planning chats (`business-discovery`, `product-spec`, `technical-plan`, `plan-phase`, `close-phase`).
2. Paste the prompt below.
3. Look at `owner-accounts.md` now and then and resolve the rows in batches.
4. When the phase report arrives, open a planning chat with the prompt at the end of this file.

## Orchestrator prompt
```text
Use the orchestrate-phase skill for phase F0 of __PROJECT_NAME__.
```
If the chat stops or gets long: new chat, same prompt. It resumes from `progress.md`.

## Orchestrator rules
1. **At most 3 subagents in parallel**, each in its own worktree.
2. **No `sleep` loops.** One `gh pr checks <nr> --watch --interval 60` per PR, run by the WP's agent only. The GitHub API
   limit (5,000 requests/hour) is shared by all agents.
3. **Local first, then the queue.** An agent finishes locally (tests, review, progress row), says "ready", and pushes when
   its turn comes, after a rebase, so CI runs once.
4. **Merge order in the table is mandatory** where written: those WPs touch the same files.
5. **Migration numbers are taken from `origin/main` at rebase**, not when the WP starts. Generated files are regenerated.
6. **Never re-run an old CI run when a newer one exists** on the same PR: the re-run cancels the new one.
7. **A network failure gets one re-run**, after the run has ended. Anything else is a real failure and gets fixed.
8. **Red `main` has priority** over new WPs and is fixed without disabling tests.
9. **Processes:** stop only PIDs you started; use your own ports and databases.
10. **Staging down is not a blocker**, but the report says what was not verified live.
11. **Provisional is not decided.** Each report names the provisional values it used.
12. After its merge a subagent reports and stops.

## Order — F0
| Step | WPs (∥ = parallel, max. 3) | Shared files and merge order |
|---|---|---|
| 1 | WP00 | alone: everything else builds on it |

## Back to planning
```text
Use the close-phase skill: F<N> of __PROJECT_NAME__ is finished. Validate the decisions and prepare F<N+1>.
```
