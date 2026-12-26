#!/usr/bin/env bash
# Did this exact content already pass CI? Prints `tested=true|false`. True only for a push that is the merge of a PR
# whose head has the same git tree and a green CI run. Any error or doubt prints false, so everything runs.
set -uo pipefail
no() { echo "tested=false"; exit 0; }
get() {
  curl -fsS --max-time 20 --retry 2 -H "Authorization: Bearer ${GH_TOKEN:-}" -H "Accept: application/vnd.github+json" \
    "${GITHUB_API_URL:-}/repos/${GITHUB_REPOSITORY:-}/$1" 2>/dev/null
}
[ "${EVENT:-}" = push ] || no
tree=$(get "git/commits/$GITHUB_SHA" | jq -er '.tree.sha' 2>/dev/null) || no
head=$(get "commits/$GITHUB_SHA/pulls" | jq -er --arg sha "$GITHUB_SHA" \
  '[.[] | select(.merged_at != null and .merge_commit_sha == $sha)][0].head.sha' 2>/dev/null) || no
head_tree=$(get "git/commits/$head" | jq -er '.tree.sha' 2>/dev/null) || no
[ "$tree" = "$head_tree" ] || no
get "actions/workflows/ci.yml/runs?head_sha=$head&event=pull_request&per_page=1" \
  | jq -e '.workflow_runs[0].conclusion == "success"' >/dev/null 2>&1 || no
echo "tested=true"
