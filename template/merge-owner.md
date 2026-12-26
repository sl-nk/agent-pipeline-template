## Merge gate (the owner merges)
1. Open the PR and wait for CI: `gh pr checks <nr> --watch --interval 60`. If red, fix it in the same branch (3 attempts at most).
2. Automatic review: a reviewer subagent (or `/code-review`) on the PR diff, with the WP file as the specification.
   Fix the real findings, wait for CI again, post the review summary as a PR comment.
3. **Do not merge.** Report the PR as ready, with the acceptance criteria checked, and stop.
- Steps marked `[OWNER]` in a WP are prepared by you (script, runbook, checklist) and executed by the owner.
