#!/bin/sh
# Runs one of FreeRide's hooks, but only in repos the plugin is responsible for.
# The plugin is installed once and active in every repo, so:
#   - a repo not linked to FreeRide (no .freeride.json) gets nothing; a
#     subfolder of a linked repo counts as linked (project-dir.sh);
#   - a repo whose old `freeride init` hooks are still registered gets
#     nothing, because those copies already run (no double nudges).
# Usage: run-hook.sh <script-name> [args...]   (hook input arrives on stdin)

# Codex sets no project folder, but runs hooks in it: that's the ".".
dir="${CLAUDE_PROJECT_DIR:-.}"
. "$(dirname "$0")/project-dir.sh"
linked=$(project_dir "$dir")
[ -n "$linked" ] || exit 0
# Codex sets PLUGIN_ROOT for plugin hooks; Claude Code sets CLAUDE_PROJECT_DIR,
# Cursor CURSOR_PROJECT_DIR.
codex=""
[ -z "$CLAUDE_PROJECT_DIR" ] && [ -n "$PLUGIN_ROOT" ] && [ -z "$CURSOR_PROJECT_DIR" ] && codex=1
# Old setup still active = its hooks are still registered in the repo's
# settings (the script files alone may be left behind after switching).
# Codex never runs Claude Code's settings, so it doesn't look there: an old
# Claude Code setup must not leave Codex with no nudges at all.
# Only the folder the session started in counts: the old setup names its scripts
# from there, so in a subfolder of the repo they can't run.
[ -z "$codex" ] && grep -qs "pre-edit-freeride-nudge.sh" "$dir/.claude/settings.json" "$dir/.claude/settings.local.json" && exit 0
# Same in Codex: a hand-made setup registers the nudges in .codex/hooks.json.
[ -z "$CLAUDE_PROJECT_DIR" ] && [ -n "$PLUGIN_ROOT" ] && grep -qs "pre-edit-freeride-nudge.sh" "$dir/.codex/hooks.json" "$linked/.codex/hooks.json" && exit 0
# And in Cursor (CURSOR_PROJECT_DIR): a hand-made .cursor/hooks.json.
[ -n "$CURSOR_PROJECT_DIR" ] && grep -qs "pre-edit-freeride-nudge.sh" "$dir/.cursor/hooks.json" && exit 0

script=$1
shift
exec "$(dirname "$0")/$script" "$@"
