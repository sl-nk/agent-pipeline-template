#!/usr/bin/env bash
# Creates labels, the phase milestone and one issue per docs/plan/wp/<PHASE>-WP*.md. Safe to run again: existing issues
# (same WP id in the title, any state) are skipped.
#   scripts/plan/create-issues.sh F0 [--dry-run] [--repo owner/name]
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
phase=""; dry=0; repo=""
while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) dry=1 ;;
    --repo) repo="${2:?--repo needs owner/name}"; shift ;;
    F[0-9]|F[0-9][0-9]) phase="$1" ;;
    *) sed -n '2,5p' "$0"; exit 2 ;;
  esac
  shift
done
[ -n "$phase" ] || { sed -n '2,5p' "$0"; exit 2; }
run() { if [ "$dry" = 1 ]; then echo "[dry-run] $*"; else "$@" >/dev/null; fi; }

set -- docs/plan/wp/"$phase"-WP*.md
[ -e "$1" ] || { echo "no WP files for $phase" >&2; exit 1; }
milestone=$(sed -nE "s/^\| ($phase — [^|]*[^| ]) *\|.*/\1/p" docs/plan/progress.md | head -1)
milestone="${milestone:-$phase}"
if [ "$dry" = 1 ]; then existing="[]"; repo="${repo:-<this repository>}"
else
  repo="${repo:-$(gh repo view --json nameWithOwner --jq .nameWithOwner)}"
  existing=$(gh issue list -R "$repo" --state all --limit 1000 --json title)
fi

run gh label create "phase:$phase" -R "$repo" --color 1D76DB --description "Phase $phase" --force
run gh label create "type:wp" -R "$repo" --color 5319E7 --description "Work package" --force
run gh label create "owner-action" -R "$repo" --color FBCA04 --description "Has [OWNER] steps" --force
if [ "$dry" = 1 ] || ! gh api "repos/$repo/milestones?state=all&per_page=100" --jq '.[].title' | grep -qxF "$milestone"; then
  run gh api "repos/$repo/milestones" -X POST -f title="$milestone"
fi

created=0; skipped=0
for f in "$@"; do
  id=$(basename "$f" .md)
  title=$(sed -n '1s/^# //p' "$f")
  if jq -e --arg id "$id:" 'any(.[]; .title | startswith($id))' <<<"$existing" >/dev/null; then skipped=$((skipped + 1)); continue; fi
  labels="phase:$phase,type:wp"
  # Owner steps other than "None."
  if awk '/^## \[OWNER\]/{p=1; next} /^## /{p=0} p' "$f" | grep -E '^- ' | grep -qvE '^- None\.?$'; then labels="$labels,owner-action"; fi
  run gh issue create -R "$repo" --title "$title" --body-file "$f" --label "$labels" --milestone "$milestone"
  created=$((created + 1))
done
echo "$phase: $created created, $skipped already there."
