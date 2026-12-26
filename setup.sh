#!/usr/bin/env bash
# Prepares a machine: command-line tools, Claude Code plugins and skills. Safe to run again: what exists is kept, and no
# settings file is edited by hand.
#   ./setup.sh                              core tools, plugins and skills
#   ./setup.sh --with node,vps,mobile,security    extra groups (or: --with all)
#   ./setup.sh --check [--with ...]         changes nothing; lists what is missing and exits 1 if something is
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
check=0; groups=" core "
while [ $# -gt 0 ]; do
  case "$1" in
    --check) check=1 ;;
    --with)
      [ $# -gt 1 ] || { echo "--with needs a list of groups" >&2; exit 2; }
      shift
      for g in $(tr ',' ' ' <<<"$1"); do
        case "$g" in
          all) groups=" core node vps mobile security " ;;
          node|vps|mobile|security) groups="$groups$g " ;;
          *) echo "unknown group: $g (node, vps, mobile, security, all)" >&2; exit 2 ;;
        esac
      done ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "unknown option: $1" >&2; exit 2 ;;
  esac
  shift
done
wanted() { case "$groups" in *" $1 "*) return 0 ;; *) return 1 ;; esac; }
missing=0
ok() { echo "  ok       $1"; }
todo() { echo "  MISSING  $1${2:+ - $2}"; missing=$((missing + 1)); }
rows() { grep -vE '^[[:space:]]*(#|$)' "$1"; }
# install <label> <hint when it cannot be installed> <command...>
install() {
  local label="$1" hint="$2" log; shift 2
  if [ "$check" = 1 ]; then todo "$label" "$hint"; return; fi
  log=$(mktemp)
  if "$@" >"$log" 2>&1 </dev/null; then echo "  added    $label"
  else todo "$label" "$hint"; tail -3 "$log" | sed 's/^/             /'; fi
  rm -f "$log"
}

echo "Tools"
while read -r cmd group formula why; do
  wanted "$group" || continue
  if command -v "$cmd" >/dev/null 2>&1; then ok "$cmd"
  elif command -v brew >/dev/null 2>&1; then install "$cmd" "$why: brew install $formula" brew install "$formula"
  else todo "$cmd" "$why. Install it with your package manager (Homebrew: https://brew.sh)"; fi
done < <(rows setup/tools.txt)

echo "Claude Code"
if ! command -v claude >/dev/null 2>&1; then
  todo claude "install it from https://claude.com/claude-code, then run this script again for plugins and skills"
else
  ok "claude $(claude --version 2>/dev/null | cut -d' ' -f1)"
  have_markets=$(claude plugin marketplace list --json 2>/dev/null </dev/null || echo '[]')
  while read -r name repo; do
    if jq -e --arg n "$name" 'any(.[]; .name == $n)' <<<"$have_markets" >/dev/null 2>&1; then ok "marketplace $name"
    else install "marketplace $name" "claude plugin marketplace add $repo" claude plugin marketplace add "$repo"; fi
  done < <(rows setup/marketplaces.txt)
  have_plugins=$(claude plugin list --json 2>/dev/null </dev/null || echo '[]')
  while read -r id group why; do
    wanted "$group" || continue
    if jq -e --arg n "$id" 'any(.[]; .id == $n)' <<<"$have_plugins" >/dev/null 2>&1; then ok "plugin $id"
    else install "plugin $id" "$why" claude plugin install "$id"; fi
  done < <(rows setup/plugins.txt)
  while read -r name source why; do
    if [ -f "${CLAUDE_CONFIG_DIR:-$HOME/.claude}/skills/$name/SKILL.md" ]; then ok "skill $name"
    else install "skill $name" "$why" npx -y skills@latest add "$source" --skill "$name" --agent claude-code --global --copy --yes; fi
  done < <(rows setup/skills.txt)
fi

echo "Accounts (yours to do; nothing here can be copied from another account)"
if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then ok "GitHub login"; else todo "GitHub login" "gh auth login"; fi
if wanted vps && command -v docker >/dev/null 2>&1; then
  if docker info >/dev/null 2>&1; then ok "Docker is running"; else todo "Docker is running" "colima start"; fi
fi
if wanted mobile; then
  if [ -d "${ANDROID_HOME:-$HOME/Library/Android/sdk}/platform-tools" ]; then ok "Android SDK"; else todo "Android SDK" "install Android Studio and open it once"; fi
  if xcodebuild -version >/dev/null 2>&1; then ok "Xcode"; else todo "Xcode" "App Store, then sign in with your Apple ID in Settings > Accounts"; fi
fi
echo "  note     Claude login and connectors (Figma, Drive...) are per account: see docs/moving-accounts.md"
echo
if [ "$missing" -gt 0 ]; then echo "$missing item(s) missing."; exit 1; fi
echo "Everything is ready. Next: ./new-project.sh"
