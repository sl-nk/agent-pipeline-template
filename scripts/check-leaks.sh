#!/usr/bin/env bash
# Stops confidential data from entering this repository. Looks at tracked files, file names and commit messages.
# Extra words (client names, domains, people) go in `.leak-denylist`, one extended regular expression per line. That file
# is ignored by git on purpose: a list of confidential words is confidential too.
set -uo pipefail
cd "$(git rev-parse --show-toplevel)" || exit 1
bad=0
report() { echo "LEAK ($1):" >&2; sed 's/^/  /' >&2; bad=1; }
scan() { # scan <label> <pattern> [allowed pattern]
  local hits
  hits=$(git grep -nIiE -e "$2" -- . ':!scripts/check-leaks.sh' | grep -vE "${3:-^$}")
  [ -z "$hits" ] || report "$1" <<<"$hits"
}
scan "private key" '-----BEGIN [A-Z ]*PRIVATE KEY|AGE-SECRET-KEY-1[A-Z0-9]'
scan "token" '(gh[pousr]_[A-Za-z0-9]{30}|github_pat_[A-Za-z0-9_]{30}|sk-ant-[A-Za-z0-9-]{20}|[sr]k_(live|test)_[A-Za-z0-9]{16}|AKIA[0-9A-Z]{16}|xox[abpr]-[A-Za-z0-9-]{10})'
scan "e-mail address" '[a-z0-9._%+-]+@[a-z0-9-]+(\.[a-z0-9-]+)*\.[a-z]{2,}' '@(example\.(com|test|org)|users\.noreply\.github\.com)|noreply@anthropic\.com'
scan "home directory" '(^|[^a-z0-9_}])/(Users|home)/[a-z0-9._-]+' '/home/deploy'
scan "IP address" '(^|[^0-9.])([0-9]{1,3}\.){3}[0-9]{1,3}([^0-9.]|$)' '127\.0\.0\.1|0\.0\.0\.0|10\.0\.2\.2|192\\?\.0\\?\.2|198\\?\.51|203\\?\.0\\?\.113'
if [ -s .leak-denylist ]; then
  hits=$(git grep -nIiE -f .leak-denylist -- .) && report "deny-list" <<<"$hits"
  hits=$(git ls-files | grep -iE -f .leak-denylist) && report "file name" <<<"$hits"
  hits=$(git log --format='%h %an %s %b' 2>/dev/null | grep -iE -f .leak-denylist) && report "commit" <<<"$hits"
else
  echo "note: no .leak-denylist, only the generic patterns were checked"
fi
[ "$bad" = 0 ] && echo "No confidential data found."
exit "$bad"
