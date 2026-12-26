#!/bin/sh
# SessionStart: makes sure the agent has FreeRide's rules, without forcing any
# tool call. The CLAUDE.md block is the main channel; this
# is the backup for repos that don't have it. Whatever this prints is added to
# the agent's context.

# Lines between "[other apps]" marks are for Codex and Cursor; the version for
# Claude's directory is built without them (scripts/build-claude-plugin.py).

dir="${CLAUDE_PROJECT_DIR:-.}"
root=$(dirname "$0")/..
. "$(dirname "$0")/project-dir.sh"
# In a subfolder of a linked repo, everything below is about the linked folder.
linked=$(project_dir "$dir")
[ -n "$linked" ] && dir=$linked

# [other apps]
# Which agent runs this: Cursor sets CURSOR_PROJECT_DIR (and CLAUDE_PROJECT_DIR),
# Codex sets PLUGIN_ROOT but not CLAUDE_PROJECT_DIR, Claude Code the rest.
# Codex and Cursor read AGENTS.md; Claude Code reads CLAUDE.md.
reads_agents_md() {
  [ -n "$CURSOR_PROJECT_DIR" ] || { [ -z "$CLAUDE_PROJECT_DIR" ] && [ -n "$PLUGIN_ROOT" ]; }
}
# [/other apps]
has_block() {
  # [other apps]
  if reads_agents_md; then
    grep -qs "freeride-start" "$dir/AGENTS.md"
    return
  fi
  # [/other apps]
  grep -qs "freeride-start" "$dir/CLAUDE.md" "$dir/.claude/CLAUDE.md"
}
# [other apps]
# AGENTS.md has its own version of the block (templates/agents-md-block.md:
# start_session once per conversation); CLAUDE.md keeps claude-md-block.md.
stamp_of() { sed -n 's/.*<!-- freeride-rules: \([0-9-]*\) -->.*/\1/p' "$1" | head -n 1; }
# [/other apps]

# An old `freeride init` connection that's still switched on. /freeride:setup
# switches it off with disabledMcpjsonServers instead of editing .mcp.json.
old_connection() {
  [ -f "$dir/.mcp.json" ] && grep -q "mcp.freeride.dev" "$dir/.mcp.json" || return 1
  ! cat "$dir/.claude/settings.local.json" "$dir/.claude/settings.json" 2>/dev/null | tr -d '\n' | grep -qE '"disabledMcpjsonServers"[^]]*"freeride"'
}

if [ -z "$linked" ]; then
  if old_connection; then
    echo "FreeRide: this repo has its own FreeRide connection (.mcp.json) and the FreeRide plugin is installed too, so FreeRide's tools appear twice. Use the repo's own FreeRide tools (the ones whose names don't start with mcp__plugin_freeride) — they know this repo's project. Running the FreeRide setup (/freeride:setup in Claude Code) switches the repo to the plugin and removes the duplicate."
  fi
  # Not linked yet. In a git repo, ask the agent to offer linking, once per
  # repo: the plugin remembers in ~/.freeride/offered (never inside the repo).
  # Empty folders, non-git folders and old setups get nothing.
  top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || exit 0
  old_connection && exit 0
  seen="$HOME/.freeride/offered/$(printf '%s' "$top" | cksum | cut -d' ' -f1)"
  [ -f "$seen" ] && exit 0
  mkdir -p "$(dirname "$seen")" 2>/dev/null && printf '%s\n' "$top" > "$seen" 2>/dev/null || exit 0
  folder=$(basename "$top")
  echo "FreeRide (the user's project workspace) is connected, but this repo isn't linked to a FreeRide project yet (no .freeride.json). Once, at the end of your first reply (after doing what the user asked, not instead of it), offer in one short line to link it. First call list_projects and pick the project whose name best matches this folder (\"$folder\") or the work, e.g. \"This folder isn't linked to FreeRide yet. Is it <project>? I can link it so your work here is tracked automatically.\" Their choices: that project, another one, a new project, or not this folder. If they agree, run FreeRide's setup (the freeride:setup skill in Claude Code, the freeride-setup skill in Codex and Cursor), which only asks again if there's an older FreeRide setup to change. If no project fits or they say no, drop it and don't ask again. Until the repo is linked or the user names a project, don't log work to FreeRide."
  exit 0
fi

if old_connection; then
  echo "FreeRide: this repo's old FreeRide connection (.mcp.json) is still switched on next to the plugin, so FreeRide's tools appear twice. Prefer the plugin's tools (mcp__plugin_freeride_freeride__*). Running the FreeRide setup (/freeride:setup in Claude Code) finishes the switch."
fi

project=$(sed -n 's/.*"project"[[:space:]]*:[[:space:]]*"\([0-9a-fA-F-]\{36\}\)".*/\1/p' "$dir/.freeride.json" | head -n 1)
echo "This repo is linked to FreeRide project $project. Pass this id as project_id to start_session (and to other FreeRide tools if FreeRide asks which project)."

# [other apps]
# Cursor can't tell the server about the repo's rules block (it sends no
# per-repo headers), so an out-of-date block is refreshed from here, with the
# plugin's own block. Claude Code and Codex get the same instruction from the
# server (mcp-server/src/rules-refresh.ts), which needs no plugin update.
if [ -n "$CURSOR_PROJECT_DIR" ] && has_block; then
  current=$(stamp_of "$root/templates/claude-md-block.md")
  agents_current=$(stamp_of "$root/templates/agents-md-block.md")
  update=""
  ask=""
  claude_stale=""
  agents_stale=""
  for entry in $(sh "$root/scripts/rules-state.sh" "$dir"); do
    file=${entry%%=*}
    rest=${entry#*=}
    if [ "$file" = "AGENTS.md" ]; then
      [ "${rest%%,*}" = "$agents_current" ] && continue
      agents_stale=1
    else
      [ "${rest%%,*}" = "$current" ] && continue
      claude_stale=1
    fi
    if grep -q "^${rest#*,} " "$root/templates/known-blocks.txt"; then
      update="$update${update:+ and }$file"
    else
      ask="$ask${ask:+ and }$file"
    fi
  done
  if [ -n "$update$ask" ]; then
    echo "FreeRide's rules in this repo are out of date."
    [ -n "$update" ] && echo "Offer the user, in one short line, to update them in $update, for example \"FreeRide's rules in ${update%% and *} are out of date. Want me to update them?\" If they agree, replace everything from <!-- freeride-start --> to <!-- freeride-end --> with the file's block below, keep the file's \"FreeRide project:\" line, if it has one, just above <!-- freeride-end -->, and change nothing outside the markers."
    [ -n "$ask" ] && echo "The block in $ask was edited by hand. Mention that, in the same offer. If they agree, replace it the same way and keep their own added lines just below <!-- freeride-end -->."
    echo "Offer once, alongside what the user asked; it doesn't need to come first. If they say no, leave it."
    if [ -n "$agents_stale" ]; then
      echo "The block for AGENTS.md:"
      cat "$root/templates/agents-md-block.md"
    fi
    if [ -n "$claude_stale" ]; then
      echo "The block for CLAUDE.md or .claude/CLAUDE.md:"
      cat "$root/templates/claude-md-block.md"
    fi
  fi
fi
# [/other apps]

if ! has_block; then
  template="$root/templates/claude-md-block.md"
  # [other apps]
  reads_agents_md && template="$root/templates/agents-md-block.md"
  # [/other apps]
  sed -e '/freeride-start/d' -e '/freeride-end/d' "$template"
  echo "(These FreeRide rules come from the FreeRide plugin because this repo's CLAUDE.md or AGENTS.md doesn't have them. The FreeRide setup can add them: /freeride:setup in Claude Code; in Codex or Cursor, ask the agent to set up FreeRide for this repo.)"
fi
exit 0
