#!/usr/bin/env bash
# The plan is consistent: every WP file is complete and listed in progress.md; no template placeholder and no server
# address is left in the documents.
set -euo pipefail
bad=0
err() { echo "  $*" >&2; bad=1; }
for f in docs/plan/wp/F*-WP*.md; do
  [ -e "$f" ] || continue
  id=$(basename "$f" .md)
  head -1 "$f" | grep -q "^# $id: ." || err "$f: the first line must be '# $id: <title>'"
  for section in "Build" "Do not" "Acceptance criteria" "Verification"; do
    grep -q "^## $section" "$f" || err "$f: section '## $section' is missing"
  done
  grep -qE '^- \[[ x]\] .' "$f" || err "$f: no acceptance criterion"
  grep -q "^| $id |" docs/plan/progress.md || err "$id is not in docs/plan/progress.md"
done
if grep -rnE '__[A-Z][A-Z_]+__' CLAUDE.md README.md docs .github scripts/plan scripts/repo; then err "template placeholders left (above)"; fi
# Documentation ranges, loopback and the Android emulator host are fine.
if grep -rnE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' docs | grep -vE '\b(127\.0\.0\.1|0\.0\.0\.0|10\.0\.2\.2|192\.0\.2\.|198\.51\.100\.|203\.0\.113\.)'; then
  err "server addresses do not belong in documents (above)"
fi
[ "$bad" = 0 ] && echo "  ok"
exit "$bad"
