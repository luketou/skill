#!/usr/bin/env bash
# Install skill packages from this repo into Claude Code (macOS, Linux, Git Bash).
# Usage: ./install.sh [--dry-run] [all | matt pstack nature hpc ...]
# Env:   CLAUDE_CONFIG_DIR (default ~/.claude), SKILLS_DIR (default $CLAUDE_CONFIG_DIR/skills)
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
CONFIG="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SKILLS="${SKILLS_DIR:-$CONFIG/skills}"
BACKUP="$CONFIG/skills-backup/$(date +%Y%m%d-%H%M%S)"
PACKAGES="matt pstack nature hpc"
DRY=0

say() { [ "$DRY" = 1 ] || echo "$@"; }
run() { if [ "$DRY" = 1 ]; then echo "  [dry-run] $*"; else "$@"; fi; }

# Move an existing file, folder or link aside before replacing it, so local edits are never lost.
backup() {
  [ -e "$1" ] || [ -L "$1" ] || return 0
  run mkdir -p "$BACKUP"
  run mv "$1" "$BACKUP/"
  say "  backed up $(basename "$1") -> $BACKUP/"
}

install_pkg() {
  local pkg="$1" dir
  [ -d "$REPO/$pkg" ] || { echo "unknown package: $pkg (choose from: $PACKAGES)" >&2; exit 1; }
  echo "== $pkg"
  for dir in "$REPO/$pkg"/*/; do
    dir="${dir%/}"
    [ -f "$dir/SKILL.md" ] || continue
    if diff -rq "$dir" "$SKILLS/$(basename "$dir")" >/dev/null 2>&1; then echo "  up to date $(basename "$dir")"; continue; fi
    backup "$SKILLS/$(basename "$dir")"
    run cp -R "$dir" "$SKILLS/"
    say "  installed $(basename "$dir")"
  done
  [ "$pkg" = pstack ] && install_pstack_config
  return 0
}

install_pstack_config() {
  local cfg="$REPO/pstack/config" claude_md="$CONFIG/CLAUDE.md" sheet="$CONFIG/pstack-models.md" ref
  ref="$sheet"; command -v cygpath >/dev/null && ref="$(cygpath -m "$sheet")"  # Git Bash: write C:/... not /c/...
  if ! cmp -s "$cfg/pstack-models.md" "$sheet"; then
    backup "$sheet"
    run cp "$cfg/pstack-models.md" "$sheet"
    say "  installed pstack-models.md"
  fi
  run touch "$claude_md"
  if ! grep -qF "@$ref" "$claude_md" 2>/dev/null; then
    [ "$DRY" = 1 ] || printf '\n@%s\n' "$ref" >> "$claude_md"
    say "  linked pstack-models.md from CLAUDE.md"
  fi
  if ! grep -qF "# Issues and grilling" "$claude_md" 2>/dev/null; then
    [ "$DRY" = 1 ] || { printf '\n'; cat "$cfg/CLAUDE.issues-and-grilling.md"; } >> "$claude_md"
    say "  added issue/grilling rules to CLAUDE.md"
  fi
}

args=()
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    -h|--help) sed -n '2,4p' "$0"; exit 0 ;;
    all) args+=($PACKAGES) ;;
    *) args+=("$a") ;;
  esac
done
[ ${#args[@]} -eq 0 ] && args=($PACKAGES)

run mkdir -p "$SKILLS"
for p in "${args[@]}"; do install_pkg "$p"; done

echo
echo "Done. Skills in $SKILLS. Start a new Claude Code session (or /reload-plugins) to load them."
case " ${args[*]} " in *" pstack "*)
  echo "pstack package also needs:"
  echo "  /plugin marketplace add michael-denyer/pstack-claude  then  /plugin install pstack@pstack-claude"
  echo "  academic-humanizer in $SKILLS (used by issue-style)" ;;
esac
