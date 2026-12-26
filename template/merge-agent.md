## Autonomous merge (the owner does not merge and does not run manual steps)
1. Open the PR and wait for CI: `gh pr checks <nr> --watch --interval 60`. If red, fix it in the same branch (3 attempts at most).
2. Automatic review: a reviewer subagent (or `/code-review`) on the PR diff, with the WP file as the specification.
   Fix the real findings, wait for CI again, post the review summary as a PR comment.
3. Rebase on `origin/main`, wait for green again, then `gh pr merge <nr> --squash --delete-branch`.
   **Only with every check green**, docs PRs included (never "pending" or "skipped" instead of green).
4. Report and stop: nothing left running in the background, no `sleep` loops.
- Steps marked `[OWNER]` in a WP are executed by you when an authenticated CLI can do them (`gh`, `git`, `ssh`). The
  exceptions are listed under "Real stops".
