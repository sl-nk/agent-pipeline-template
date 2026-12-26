#!/usr/bin/env bash
# Creates a project with the pipeline. Asks for what is missing when run in a terminal.
#   ./new-project.sh --name "My App" --slug my-app --dir ~/code/my-app
#       [--modules node-monorepo,deploy-vps,mobile-expo,mac-runner]
#       [--merge agent|owner]          who merges PRs after CI and review (default: agent)
#       [--language French]            language agents use with the owner (default: English)
#       [--ui "French and English"]    languages of the product (default: English)
#       [--github owner]               also creates the PRIVATE repository owner/slug, issues and branch protection
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
die() { echo "new-project: $*" >&2; exit 2; }
name=""; slug=""; dir=""; modules=""; merge=agent; language=English; ui=English; github=""; modules_given=0
while [ $# -gt 0 ]; do
  case "$1" in -h|--help) sed -n '2,8p' "$0"; exit 0 ;; esac
  [ $# -gt 1 ] || die "$1 needs a value"
  case "$1" in
    --name) name="$2" ;; --slug) slug="$2" ;; --dir) dir="$2" ;; --modules) modules="$2"; modules_given=1 ;;
    --merge) merge="$2" ;; --language) language="$2" ;; --ui) ui="$2" ;; --github) github="$2" ;;
    *) die "unknown option: $1" ;;
  esac
  shift 2
done
ask() { # ask <question> <default>
  local answer
  if [ ! -t 0 ]; then echo "$2"; return; fi
  read -r -p "$1${2:+ [$2]}: " answer; echo "${answer:-$2}"
}
[ -n "$name" ] || name=$(ask "Project name" "")
[ -n "$name" ] || die "--name is required"
suggested=$(tr '[:upper:]' '[:lower:]' <<<"$name" | LC_ALL=C sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')
[ -n "$slug" ] || slug=$(ask "Short name for files and services" "$suggested")
[ -n "$dir" ] || dir=$(ask "Folder" "$(dirname "$root")/$slug")
[ "$modules_given" = 1 ] || modules=$(ask "Modules, comma separated ($(cd "$root/template/modules" && echo *))" "")

# Everything is checked before the first file is written.
[[ "$slug" =~ ^[a-z][a-z0-9-]{1,38}[a-z0-9]$ ]] || die "slug '$slug': 3-40 lowercase letters, digits and dashes, starting with a letter"
case "$name$language$ui" in *$'\n'*) die "names must be on one line" ;; esac
case "$merge" in agent|owner) ;; *) die "--merge is agent or owner" ;; esac
modules=$(tr ',' ' ' <<<"$modules")
for m in $modules; do [ -d "$root/template/modules/$m" ] || die "unknown module '$m' ($(cd "$root/template/modules" && echo *))"; done
if [ -e "$dir" ] && [ -n "$(ls -A "$dir" 2>/dev/null)" ]; then die "$dir is not empty"; fi
if [ -n "$github" ]; then
  gh auth status >/dev/null 2>&1 || die "--github needs a login: gh auth login"
  if gh repo view "$github/$slug" >/dev/null 2>&1; then die "$github/$slug already exists on GitHub"; fi
fi

mkdir -p "$dir"; dir="$(cd "$dir" && pwd)"
cp -R "$root/template/base/." "$dir/"
for m in $modules; do
  cp -R "$root/template/modules/$m/files/." "$dir/"
  cat "$root/template/modules/$m/CLAUDE.fragment.md" >>"$dir/CLAUDE.md"
done
if [ "$merge" = agent ]; then policy="Agents merge their own PRs after green CI and an automatic review"
else policy="Agents prepare PRs; the owner merges"; fi
P_RULES=$(cat "$root/template/merge-$merge.md") P_NAME="$name" P_SLUG="$slug" P_DB=$(tr '-' '_' <<<"$slug") \
P_LANG="$language" P_UI="$ui" P_DATE=$(date +%F) P_POLICY="$policy" \
  find "$dir" -type f -exec perl -pi -e '
    s/__MERGE_RULES__/$ENV{P_RULES}/g; s/__PROJECT_SLUG__/$ENV{P_SLUG}/g; s/__PROJECT_DB__/$ENV{P_DB}/g;
    s/__OWNER_LANGUAGE__/$ENV{P_LANG}/g; s/__UI_LANGUAGES__/$ENV{P_UI}/g; s/__DATE__/$ENV{P_DATE}/g;
    s/__MERGE_POLICY__/$ENV{P_POLICY}/g; s/__PROJECT_NAME__/$ENV{P_NAME}/g;' {} +
cd "$dir"
git init -q -b main
git add -A
git commit -q -m "chore: start $slug from the agent pipeline template"
echo "Created $dir"

if [ -n "$github" ]; then
  gh repo create "$github/$slug" --private --source . --push >/dev/null
  echo "Private repository: https://github.com/$github/$slug"
  bash scripts/plan/create-issues.sh F0 || echo "Issues were not created; run scripts/plan/create-issues.sh F0 again." >&2
  bash scripts/repo/protect-main.sh || true
fi
cat <<TXT

Next: open Claude Code in $dir and write
  Use the business-discovery skill. I want to talk about the idea for $name.
TXT
