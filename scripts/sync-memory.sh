#!/usr/bin/env bash
# Sync Claude Code's local auto-memory  <->  the repo's portable .project-memory/
#
#   bash scripts/sync-memory.sh pull   # repo  -> local   (Claude: session START, right after git pull)
#   bash scripts/sync-memory.sh push   # local -> repo    (Claude: session END, before git commit)
#   bash scripts/sync-memory.sh status # show differences, change nothing
#
# Why: Codex edits .project-memory/ directly in the repo, while Claude Code writes its
# auto-memory to ~/.claude/projects/<path-key>/memory/. A blind `cp local/* repo/` would
# overwrite notes Codex changed. This script copies a file only when the destination is
# missing, or when the source is newer. If both sides changed and the destination is
# newer, it prints a WARN and leaves the file alone, so a human or agent can merge it.
# Deletions are not propagated: to delete a note, remove it from both places.
#
# Override the local dir with CLAUDE_MEMORY_DIR=/path/to/memory if auto-detection is wrong.
set -euo pipefail

mode="${1:-status}"
cd "$(git rev-parse --show-toplevel)"
REPO_DIR=".project-memory"

if [ -n "${CLAUDE_MEMORY_DIR:-}" ]; then
  LOCAL_DIR="$CLAUDE_MEMORY_DIR"
else
  # Claude Code keys the dir by the project path, every non-alphanumeric char -> '-'
  # (e.g. C:\aeo-geo-optimization -> c--aeo-geo-optimization; Windows paths are case-insensitive).
  proj="$(pwd -W 2>/dev/null || pwd)"
  key="$(printf '%s' "$proj" | sed 's/[^A-Za-z0-9]/-/g')"
  lower_first="$(printf '%s' "${key:0:1}" | tr 'A-Z' 'a-z')${key:1}"
  LOCAL_DIR="$HOME/.claude/projects/$lower_first/memory"
fi

sync_dir() { # $1=src $2=dst $3=apply(1|0)
  local src="$1" dst="$2" apply="$3" n_copy=0 n_warn=0 f b d
  [ "$apply" = 1 ] && mkdir -p "$dst"
  for f in "$src"/*.md; do
    [ -e "$f" ] || continue
    b="$(basename "$f")"; d="$dst/$b"
    if [ ! -e "$d" ]; then
      echo "  + $b"; n_copy=$((n_copy+1)); [ "$apply" = 1 ] && cp "$f" "$d"
    elif cmp -s "$f" "$d"; then
      :
    elif [ "$f" -nt "$d" ]; then
      echo "  ~ $b"; n_copy=$((n_copy+1)); [ "$apply" = 1 ] && cp "$f" "$d"
    else
      echo "  ! WARN $b: both sides differ and $dst is newer. NOT overwritten, merge by hand."
      n_warn=$((n_warn+1))
    fi
  done
  echo "  -> $n_copy to copy, $n_warn conflict(s)"
}

echo "repo : $REPO_DIR"
echo "local: $LOCAL_DIR"
case "$mode" in
  pull)   echo "pull (repo -> local):"; sync_dir "$REPO_DIR" "$LOCAL_DIR" 1 ;;
  push)   [ -d "$LOCAL_DIR" ] || { echo "local memory dir not found; set CLAUDE_MEMORY_DIR"; exit 1; }
          echo "push (local -> repo):"; sync_dir "$LOCAL_DIR" "$REPO_DIR" 1 ;;
  status) echo "repo -> local would copy:"; sync_dir "$REPO_DIR" "$LOCAL_DIR" 0
          if [ -d "$LOCAL_DIR" ]; then echo "local -> repo would copy:"; sync_dir "$LOCAL_DIR" "$REPO_DIR" 0; fi ;;
  *) echo "usage: $0 pull|push|status"; exit 2 ;;
esac
