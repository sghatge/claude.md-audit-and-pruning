#!/usr/bin/env bash
#
# Back up a project's Claude Code instruction files before you edit them.
#
# Usage:  bash backup-claude-config.sh [PROJECT_FOLDER]     (default: current folder)
#
# Copies CLAUDE.md, CLAUDE.local.md, AGENTS.md and .claude/ into a new folder:
#   PROJECT_FOLDER/.claude-archive/YYYY-MM-DD_HHMMSS/
#
# - Never reuses a backup folder. If the name is taken, it adds _2, _3 and so on.
# - Never changes or deletes your original files.
# - Checks every copy against the original. A failed backup exits with an error
#   and keeps a file called INCOMPLETE in its folder.
# - Skips .claude/worktrees/, which can hold whole copies of the repository.
#
# Copies are renamed (CLAUDE.md.bak, dot-claude/) so that Claude Code does not
# pick them up as live instructions.

set -euo pipefail
umask 077   # backups can hold private settings, so only you can open them

die() { echo "ERROR: $*" >&2; exit 1; }

case "${1:-}" in
  -h|--help) sed -n '3,18s/^# \{0,1\}//p' "$0"; exit 0 ;;
  -*) die "unknown option: $1" ;;
esac
[ "$#" -le 1 ] || die "give one project folder only"

project="${1:-.}"
[ -d "$project" ] || die "folder not found: $project"
project="$(cd -- "$project" && pwd)"
cd -- "$project"

# Is there anything to back up?
found=0
for name in CLAUDE.md CLAUDE.local.md AGENTS.md; do
  [ ! -f "$name" ] || found=1
done
[ ! -d .claude ] || found=1
[ "$found" -eq 1 ] || die "no CLAUDE.md, CLAUDE.local.md, AGENTS.md or .claude folder in $project"

archive=".claude-archive"
mkdir -p "$archive"
# Keep backups out of git without touching the project's own .gitignore.
[ -e "$archive/.gitignore" ] || echo '*' > "$archive/.gitignore"

# mkdir without -p fails if the folder exists, so an old backup is never reused.
stamp="$(date +%Y-%m-%d_%H%M%S)"
dest="$archive/$stamp"
n=1
until mkdir "$dest" 2>/dev/null; do
  [ -e "$dest" ] || die "cannot create $project/$dest"
  n=$((n + 1))
  dest="$archive/${stamp}_$n"
done
echo "This backup did not finish. Do not rely on it." > "$dest/INCOMPLETE"

for name in CLAUDE.md CLAUDE.local.md AGENTS.md; do
  [ -f "$name" ] || continue
  cp -p "$name" "$dest/$name.bak"
  cmp -s "$name" "$dest/$name.bak" || die "copy does not match the original: $name"
  echo "  saved $name ($(wc -l < "$name" | tr -d ' ') lines, $(wc -c < "$name" | tr -d ' ') bytes)"
done

if [ -d .claude ]; then
  mkdir "$dest/dot-claude"
  # These three patterns cover normal and hidden names, but not "." or "..".
  for item in .claude/* .claude/.[!.]* .claude/..?*; do
    [ -e "$item" ] || [ -L "$item" ] || continue
    base="${item##*/}"
    if [ "$base" = worktrees ]; then
      echo "  skipped .claude/worktrees"
      continue
    fi
    cp -pPR "$item" "$dest/dot-claude/"
    if [ -L "$item" ]; then
      [ "$(readlink "$item")" = "$(readlink "$dest/dot-claude/$base")" ] || die "link does not match: $item"
    else
      diff -r "$item" "$dest/dot-claude/$base" >/dev/null 2>&1 || {
        # A link to a missing file also makes diff fail, so name that cause.
        die "copy does not match the original, or it holds a broken link: $item"
      }
    fi
  done
  echo "  saved .claude/ ($(find "$dest/dot-claude" -type f | wc -l | tr -d ' ') files)"
  links="$(find "$dest/dot-claude" -type l | wc -l | tr -d ' ')"
  [ "$links" -eq 0 ] || echo "  note: $links link(s) saved as links. The files they point to are not in this backup."
fi

rm "$dest/INCOMPLETE"
echo "Backup complete: $project/$dest"

nested="$(find . \( -name node_modules -o -name .git -o -name "$archive" -o -path ./.claude \) -prune -o \
  -mindepth 2 \( -name CLAUDE.md -o -name CLAUDE.local.md -o -name AGENTS.md \) -print 2>/dev/null || true)"
if [ -n "$nested" ]; then
  echo "Not in this backup (run the script on these folders too if you plan to edit them):"
  printf '%s\n' "$nested"
fi
