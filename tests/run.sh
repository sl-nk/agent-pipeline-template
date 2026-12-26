#!/usr/bin/env bash
# Tests of the template: generates projects in a temporary folder and checks them. No network, no GitHub, no changes to
# your home folder.
set -uo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.test GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.test
passed=0; failed=0
t() { # t <description> <command...>
  local what="$1"; shift
  if "$@" >"$tmp/out" 2>&1; then passed=$((passed + 1)); echo "ok    $what"
  else failed=$((failed + 1)); echo "FAIL  $what"; tail -15 "$tmp/out" | sed 's/^/        /'; fi
}
fails_with() { local code="$1"; shift; "$@"; [ $? = "$code" ]; }
new() { "$root/new-project.sh" "$@" </dev/null; }

# 1. every combination of modules gives a clean project whose own checks pass
modules=(node-monorepo deploy-vps mobile-expo mac-runner)
clean_project() {
  local d="$1"
  ! grep -rnE '__[A-Z][A-Z_]+__' "$d" --exclude-dir=.git --include='*' | grep -v 'checks.d/10-plan.sh' || return 1
  [ -z "$(git -C "$d" status --porcelain)" ] || return 1
  (cd "$d" && bash scripts/ci/check.sh)
}
combination() { # combination <mask>; writes <mask>.log and, on success, <mask>.ok
  local list="" i
  for i in 0 1 2 3; do [ $(($1 >> i & 1)) = 1 ] && list="$list${list:+,}${modules[$i]}"; done
  echo "${list:-none}" >"$tmp/$1.list"
  new --name "Demo" --slug "demo-$1" --dir "$tmp/m$1" --modules "$list" >"$tmp/$1.log" 2>&1 \
    && clean_project "$tmp/m$1" >>"$tmp/$1.log" 2>&1 && touch "$tmp/$1.ok"
}
# Independent of each other: 4 at a time.
for first in 0 4 8 12; do
  for mask in $(seq "$first" $((first + 3))); do combination "$mask" & done
  wait
done
for mask in $(seq 0 15); do
  t "modules [$(cat "$tmp/$mask.list")]" bash -c "[ -e '$tmp/$mask.ok' ] || { cat '$tmp/$mask.log'; exit 1; }"
done

# 2. a difficult name appears literally
name="A & B / \"C\" \$HOME 'd' \\1 @x"
new --name "$name" --slug tricky --dir "$tmp/tricky" --modules "node-monorepo,deploy-vps" >/dev/null 2>&1
t "difficult name is literal in README" grep -qxF "# $name" "$tmp/tricky/README.md"
t "difficult name does not reach JSON" jq -e '.name == "tricky"' "$tmp/tricky/package.json"
t "difficult name: checks pass" clean_project "$tmp/tricky"

# 3. refusals write nothing
mkdir "$tmp/full" && echo keep >"$tmp/full/file"
t "a folder that is not empty is refused" fails_with 2 new --name X --slug xxx --dir "$tmp/full" --modules ""
t "...and is untouched" test "$(ls -A "$tmp/full")" = file
t "an unknown module is refused" fails_with 2 new --name X --slug xxx --dir "$tmp/none" --modules "node-monorepo,nope"
t "...and nothing is created" test ! -e "$tmp/none"
t "a bad slug is refused" fails_with 2 new --name X --slug "Bad Slug" --dir "$tmp/none" --modules ""
t "a missing name is refused" fails_with 2 new --slug xxx --dir "$tmp/none" --modules ""

# 4. merge policy
new --name X --slug xxx --dir "$tmp/owner" --modules "" --merge owner >/dev/null 2>&1
t "owner policy: agents do not merge" grep -q 'Do not merge' "$tmp/owner/CLAUDE.md"
t "agent policy: agents merge" grep -q 'gh pr merge' "$tmp/m0/CLAUDE.md"
t "no other file contradicts the owner policy" bash -c "! grep -rn 'gh pr merge' '$tmp/owner' --exclude-dir=.git"

# 5. the plan check catches a broken plan
broken() { (cd "$tmp/m0" && bash scripts/ci/checks.d/10-plan.sh); }
printf '# F0-WP01: Something\n' >"$tmp/m0/docs/plan/wp/F0-WP01.md"
t "an incomplete work package fails the check" fails_with 1 broken
rm "$tmp/m0/docs/plan/wp/F0-WP01.md"
echo "server 8.8.""8.8" >>"$tmp/m0/docs/plan/progress.md"
t "a server address in the plan fails the check" fails_with 1 broken
git -C "$tmp/m0" checkout -q .
t "issues for a phase (dry run)" bash -c "cd '$tmp/m0' && bash scripts/plan/create-issues.sh F0 --dry-run | grep -q 'F0-WP00: '"

# a workspace with only packages/ (or only apps/) is still checked; pnpm is a stub that records its calls
node_check() {
  mkdir -p "$tmp/m1/$1/core" "$tmp/bin"; echo '{}' >"$tmp/m1/$1/core/package.json"
  printf '#!/bin/sh\necho "$@" >>"%s/pnpm.log"\n' "$tmp" >"$tmp/bin/pnpm"; chmod +x "$tmp/bin/pnpm"; : >"$tmp/pnpm.log"
  (cd "$tmp/m1" && PATH="$tmp/bin:$PATH" bash scripts/ci/checks.d/40-node.sh); rm -r "$tmp/m1/$1"
  grep -q 'turbo run lint typecheck test' "$tmp/pnpm.log"
}
t "node checks run with only packages/" node_check packages
t "node checks run with only apps/" node_check apps

# 6. skills load: name = folder, description present
skills() {
  local f n
  for f in "$root"/template/base/.claude/skills/*/SKILL.md; do
    n=$(basename "$(dirname "$f")")
    sed -n '2p' "$f" | grep -qx "name: $n" && sed -n '3p' "$f" | grep -q '^description: Use when' || { echo "$f"; return 1; }
    grep -q "\`$n\`" "$root/template/base/CLAUDE.md" || { echo "$n is not in CLAUDE.md"; return 1; }
  done
}
t "skills are well formed and listed in CLAUDE.md" skills
t "project settings are valid JSON" jq -e .enabledPlugins "$root/template/base/.claude/settings.json"

# 7. the leak scan finds planted data
leak() { # leak <content> [deny-list]
  local d; d=$(mktemp -d "$tmp/leak.XXXX"); git -C "$d" init -q
  mkdir "$d/scripts"; cp "$root/scripts/check-leaks.sh" "$d/scripts/"
  printf '%s\n' "$1" >"$d/note.md"; [ -z "${2:-}" ] || printf '%s\n' "$2" >"$d/.leak-denylist"
  git -C "$d" add note.md scripts; git -C "$d" commit -qm x
  (cd "$d" && bash scripts/check-leaks.sh)
}
for sample in "ghp_""abcdefghijklmnopqrstuvwxyz0123456789" "person@""company.com" "/Users/""someone/code" "address 8.8.""4.4" "-----BEGIN OPENSSH ""PRIVATE KEY-----"; do
  t "leak found: ${sample:0:12}..." bash -c "$(declare -f leak); root='$root' tmp='$tmp'; ! leak '$sample'"
done
t "leak found: deny-listed word" bash -c "$(declare -f leak); root='$root' tmp='$tmp'; ! leak 'about SecretClient' 'secretclient'"
t "clean text passes" bash -c "$(declare -f leak); root='$root' tmp='$tmp'; leak 'mail a@example.test, 127.0.0.1'"

# 8. setup.sh --check changes nothing and names what is missing
bare_check() {
  mkdir -p "$tmp/home"
  HOME="$tmp/home" CLAUDE_CONFIG_DIR="$tmp/home/.claude" PATH=/usr/bin:/bin "$root/setup.sh" --check >"$tmp/check"
  [ $? = 1 ] && grep -q 'MISSING  claude' "$tmp/check" && [ -z "$(ls -A "$tmp/home")" ]
}
t "setup --check on a bare machine" bare_check
t "setup refuses an unknown group" fails_with 2 "$root/setup.sh" --check --with nope

echo; echo "$passed passed, $failed failed"
[ "$failed" = 0 ]
