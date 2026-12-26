#!/usr/bin/env bash
# Merge settings and branch protection on `main`: checks required for everyone, admins included; linear history; no
# force-push. No required approval: agents open PRs with the owner's account, and GitHub does not let an author approve.
#   scripts/repo/protect-main.sh [extra-check...]
set -euo pipefail
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
gh api -X PATCH "repos/$repo" -F delete_branch_on_merge=true -F allow_squash_merge=true \
  -F allow_merge_commit=false -F allow_rebase_merge=false >/dev/null
echo "$repo: squash merge only, branches deleted after merge."
contexts=$(printf '%s\n' checks security "$@" | jq -R . | jq -sc 'map(select(. != ""))')
if out=$(jq -n --argjson c "$contexts" '{required_status_checks: {strict: true, contexts: $c}, enforce_admins: true,
  required_pull_request_reviews: null, restrictions: null, required_linear_history: true, allow_force_pushes: false,
  allow_deletions: false}' | gh api -X PUT "repos/$repo/branches/main/protection" --input - 2>&1); then
  echo "main: protected, required checks $contexts."
elif grep -q "Upgrade to GitHub" <<<"$out"; then
  echo "main: NOT protected. GitHub offers this on private repositories only with a paid plan." >&2
  echo "The merge gate in CLAUDE.md still applies, but nothing enforces it. Add it to docs/plan/owner-accounts.md." >&2
  exit 3
else echo "$out" >&2; exit 1; fi
