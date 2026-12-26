#!/bin/sh
# Which folder holds this session's FreeRide link (.freeride.json).
# Sourced, not run: . "$(dirname "$0")/project-dir.sh"
#
# project_dir <folder> prints that folder when it has .freeride.json, or else
# the nearest one above it, up to the root of the git repo they're in. It prints
# nothing when there's none. Someone who starts in repo/app is in the same
# project as in repo, but a link outside the repo never counts.
# No git command: this runs on every edit.

project_dir() {
  [ -n "$1" ] || return 0
  [ -f "$1/.freeride.json" ] && printf '%s' "$1" && return 0
  up=$(CDPATH="" cd "$1" 2>/dev/null && pwd -P) || return 0
  found=""
  while [ -n "$up" ]; do
    [ -z "$found" ] && [ -f "$up/.freeride.json" ] && found=$up
    # A repo's root has .git: a folder, or a file in a worktree or submodule.
    [ -e "$up/.git" ] && printf '%s' "$found" && return 0
    up=${up%/*}
  done
}
