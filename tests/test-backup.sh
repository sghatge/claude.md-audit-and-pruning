#!/usr/bin/env bash
# Runs the backup script on a throwaway copy of examples/before and checks the result.
# Usage: bash tests/test-backup.sh
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
script="$root/scripts/backup-claude-config.sh"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
p="$tmp/sample project"          # the space in the name is deliberate
cp -R "$root/examples/before" "$p"
mkdir -p "$p/.claude/worktrees/big" "$p/email"
echo private > "$p/.claude/.hidden"
echo nested > "$p/email/CLAUDE.md"
fails=0
check() { local label="$1"; shift; if "$@"; then echo "PASS  $label"; else echo "FAIL  $label"; fails=$((fails + 1)); fi; }
backups() { find "$p/.claude-archive" -mindepth 1 -maxdepth 1 -type d | sort; }

# Freeze the clock, so that every run wants the same folder name.
mkdir "$tmp/bin"; printf '#!/bin/sh\necho 2027-01-01_090000\n' > "$tmp/bin/date"; chmod +x "$tmp/bin/date"
run() { PATH="$tmp/bin:$PATH" bash "$script" "$@"; }

cp -R "$p" "$tmp/original"
out="$(run "$p")"
first="$p/.claude-archive/2027-01-01_090000"
check "creates a dated backup folder"          test -d "$first"
check "CLAUDE.md copy is identical"            cmp -s "$p/CLAUDE.md" "$first/CLAUDE.md.bak"
check "settings.json copy is identical"        cmp -s "$p/.claude/settings.json" "$first/dot-claude/settings.json"
check "hidden files are copied"                test -f "$first/dot-claude/.hidden"
check "worktrees are skipped"                  test ! -e "$first/dot-claude/worktrees"
check "no INCOMPLETE marker after success"     test ! -e "$first/INCOMPLETE"
check "warns about a nested CLAUDE.md"         grep -q './email/CLAUDE.md' <<< "$out"
check "originals are unchanged"                diff -r -x .claude-archive "$tmp/original" "$p"

cp -R "$first" "$tmp/first-before"
echo "changed after backup 1" >> "$p/CLAUDE.md"
run "$p" >/dev/null; run "$p" >/dev/null
check "three runs in one second give 3 folders" test "$(backups | wc -l | tr -d ' ')" = 3
check "first backup is untouched by later runs" diff -r "$tmp/first-before" "$first"
check "second backup holds the newer text"      grep -q "changed after backup 1" "${first}_2/CLAUDE.md.bak"

cp -p "$first/CLAUDE.md.bak" "$p/CLAUDE.md"; rm "$p/.claude/settings.json"
cp -pPR "$first/dot-claude/." "$p/.claude/"
check "restore commands bring the files back"   diff -r -x .claude-archive "$tmp/original" "$p"

git -C "$p" init -q; git -C "$p" add -A
check "git ignores the archive"  test -z "$(git -C "$p" ls-files .claude-archive)"

ln -s /nonexistent/file "$p/.claude/rules-link"; mkdir "$p/.claude/rules"; ln -s /nonexistent/x "$p/.claude/rules/broken.md"
if run "$p" >/dev/null 2>&1; then bad=1; else bad=0; fi
check "a copy it cannot verify exits with an error" test "$bad" = 0
check "and keeps the INCOMPLETE marker"             test -f "${first}_4/INCOMPLETE"

mkdir "$tmp/empty"
if run "$tmp/empty" >/dev/null 2>&1; then bad=1; else bad=0; fi
check "a folder with nothing to save exits with an error" test "$bad" = 0
check "and gets no archive folder"                        test ! -e "$tmp/empty/.claude-archive"

echo; if [ "$fails" -eq 0 ]; then echo "All checks passed."; else echo "$fails check(s) failed."; exit 1; fi
