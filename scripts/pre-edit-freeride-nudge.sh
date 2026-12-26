#!/bin/bash
# PreToolUse hook (Edit/Write, and Bash commands that write files): nudges the
# agent that FreeRide is connected before code changes begin. Fires once per
# work stretch — before the first edit since the last complete_work/start_session.
#
# This fires BEFORE the edit, but the transcript may already hold it, so only
# what comes before it counts (up_to_call). If any prior Edit/Write exists since
# the last tracking call, this isn't the first edit — stay silent.

INPUT=$(cat)
. "$(dirname "$0")/edit-patterns.sh"
TRANSCRIPT=$(echo "$INPUT" | jq -r '.transcript_path // empty')

# Need transcript to check
if [ -z "$TRANSCRIPT" ] || [ ! -f "$TRANSCRIPT" ]; then
  exit 0
fi

# Read a larger window to find FreeRide tools across turns
RECENT=$(tail -500 "$TRANSCRIPT")

# Find the last FreeRide tracking call (complete_work or start_session).
LAST_TRACKED_LINE=$(echo "$RECENT" | grep -nE '"name":"mcp__[^"]*__(complete_work|start_session)"' | tail -1 | cut -d: -f1)
TRACKED=""
if [ -n "$LAST_TRACKED_LINE" ]; then
  TRACKED=$(echo "$RECENT" | sed -n "${LAST_TRACKED_LINE}p")
  RECENT=$(echo "$RECENT" | tail -n +"$((LAST_TRACKED_LINE + 1))")
fi

# If the agent called begin_work since the last tracking point, it's already engaged.
if echo "$RECENT" | grep -qE '"name":"mcp__[^"]*__begin_work"'; then
  exit 0
fi

# A shell command only counts if it writes files.
TOOL_COMMAND=$(echo "$INPUT" | jq -r '.tool_input.command // empty' 2>/dev/null)
if [ -n "$TOOL_COMMAND" ] && ! is_write_command "$TOOL_COMMAND"; then
  exit 0
fi

# If there are already edits (edit tools or shell writes) since the last
# tracking point, this isn't the first edit — stay silent.
CALL_ID=$(echo "$INPUT" | jq -r '.tool_use_id // empty' 2>/dev/null)
if [ "$(count_edits "$(up_to_call "$RECENT" "$CALL_ID")")" -gt 0 ]; then
  exit 0
fi

# Say it once per stretch. Of several edits made at once, none may be in the
# transcript yet, so a note is kept: an empty folder named after a checksum of
# this conversation and its last tracking call. mkdir lets only one make it.
NOTES="$HOME/.freeride/nudged"
STRETCH=$(printf '%s %s' "$TRANSCRIPT" "$TRACKED" | cksum | tr ' ' '-')
if mkdir -p "$NOTES" 2>/dev/null && [ -w "$NOTES" ]; then
  mkdir "$NOTES/$STRETCH" 2>/dev/null || exit 0
  find "$NOTES" -mindepth 1 -maxdepth 1 -type d -mtime +30 -exec rmdir {} + 2>/dev/null
fi

# First Edit/Write since last tracking call, no FreeRide engagement — nudge.
cat <<'HOOK_OUTPUT'
{
  "hookSpecificOutput": {
    "hookEventName": "PreToolUse",
    "additionalContext": "FreeRide is connected. What you track now is the context the next session starts with. For substantial work on an area, begin_work(area_id) loads the context you need before coding. For smaller changes, complete_work(area_id, summary) after you're done is enough. You decide which fits."
  }
}
HOOK_OUTPUT
exit 0
