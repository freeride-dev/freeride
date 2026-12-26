#!/bin/sh
# Claude Code runs this when it connects to the FreeRide server, with the
# session's folder as $1 (the repo, or a folder in it). It prints the headers to
# send: the plugin version; when the repo is linked, its project (read from
# .freeride.json); and when the repo has FreeRide's rules block, its state
# (rules-state.sh), so the server can refresh a block that's out of date.
# Sign-in is handled by Claude Code itself.
# Plain sh + sed so it needs nothing installed.

root=$(dirname "$0")/..
. "$(dirname "$0")/project-dir.sh"
version=$(sed -n 's/.*"version"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$root/.claude-plugin/plugin.json" | head -n 1)

linked=$(project_dir "$1")
project=""
if [ -n "$linked" ]; then
  project=$(sed -n 's/.*"project"[[:space:]]*:[[:space:]]*"\([0-9a-fA-F-]\{36\}\)".*/\1/p' "$linked/.freeride.json" | head -n 1)
fi

rules=""
[ -n "$1" ] && rules=$(sh "$root/scripts/rules-state.sh" "${linked:-$1}" 2>/dev/null)

# [own list only]
# How this Claude Code keeps the plugin current (auto-update, when it last fetched, the versions
# installed), so FreeRide can tell why a plugin is behind. Only safe characters, never required.
updates=$(sh "$root/scripts/update-state.sh" "$1" 2>/dev/null | tr -cd 'A-Za-z0-9=;:._+-' | cut -c1-300)
# [/own list only]

headers=$(printf '"X-FreeRide-Version":"plugin-%s"' "$version")
[ -n "$project" ] && headers=$(printf '%s,"X-FreeRide-Project":"%s"' "$headers" "$project")
[ -n "$rules" ] && headers=$(printf '%s,"X-FreeRide-Rules":"%s"' "$headers" "$rules")
# [own list only]
[ -n "$updates" ] && headers=$(printf '%s,"X-FreeRide-Updates":"%s"' "$headers" "$updates")
# [/own list only]
printf '{%s}\n' "$headers"
