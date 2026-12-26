#!/usr/bin/env bash
# Secrets of a GitHub Environment, from the list infra/secrets/<env>.list (names only, never values).
#   scripts/repo/secrets.sh check staging      what is missing
#   scripts/repo/secrets.sh generate staging   creates the missing random ones; never replaces an existing one
#   scripts/repo/secrets.sh set staging NAME   asks for one value, hidden
# List format: NAME <random|ask|optional> description
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/../.."
cmd="${1:-}"; env="${2:-}"
[ -n "$cmd" ] && [ -n "$env" ] || { sed -n '2,7p' "$0"; exit 2; }
list="infra/secrets/$env.list"
[ -f "$list" ] || { echo "no $list: nothing needs a secret yet"; exit 0; }
existing() { gh secret list --env "$env" --json name --jq '.[].name' 2>/dev/null || true; }
case "$cmd" in
  check)
    have=$(existing); missing=0
    while read -r name kind desc; do
      case "$name" in ''|\#*) continue ;; esac
      if grep -qx "$name" <<<"$have"; then echo "ok        $name"
      elif [ "$kind" = optional ]; then echo "optional  $name - $desc"
      else echo "MISSING   $name ($kind) - $desc"; missing=1; fi
    done <"$list"
    exit "$missing" ;;
  generate)
    gh api -X PUT "repos/{owner}/{repo}/environments/$env" >/dev/null
    have=$(existing)
    while read -r name kind _; do
      [ "$kind" = random ] || continue
      if grep -qx "$name" <<<"$have"; then echo "kept      $name"; continue; fi
      openssl rand -hex 32 | gh secret set "$name" --env "$env" >/dev/null
      echo "created   $name"
    done <"$list" ;;
  set) gh secret set "${3:?name of the secret}" --env "$env" ;;
  *) sed -n '2,7p' "$0"; exit 2 ;;
esac
