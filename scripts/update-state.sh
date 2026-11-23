#!/bin/sh
# How this Claude Code keeps FreeRide's plugin up to date, as one short line
# for the X-FreeRide-Updates header (headers.sh), so FreeRide can see why
# someone's plugin is behind (Nick St, 2026-11-23). $1 is the repo folder.
#
#   auto=on;src=m;blocked=0;from=github;fetched=2026-11-23T10:41:43.154Z;
#   scope=local;updated=2026-11-23T10:15:57.220Z;installs=6;oldest=0.1.0;newest=0.1.35
#
# auto     FreeRide marketplace's auto-update: on, off, or unset (Claude Code's default, off)
# src      where that came from: s = an extraKnownMarketplaces entry in a settings file,
#          m = known_marketplaces.json (the /plugin toggle), d = neither
# blocked  1 when an environment variable turns Claude Code's update pass off
# from     how the marketplace was added (github, git, url, directory, …)
# fetched  when Claude Code last refreshed FreeRide's marketplace
# scope    this install's scope (user, project, local); updated: when it last updated
# installs, oldest, newest: FreeRide's installs on this computer and their versions
#
# Sends no paths, names or settings beyond these. Prints nothing when it
# can't tell, and never fails: the connection doesn't depend on it.
# Reads Claude Code's own files, which its docs describe but don't promise
# to keep as they are, so anything unexpected just leaves a field out.

here=$(cd "$(dirname "$0")" 2>/dev/null && pwd -P) || exit 0
root=$(cd "$here/.." 2>/dev/null && pwd -P) || exit 0
proj=$1
cfg=${CLAUDE_CONFIG_DIR:-$HOME/.claude}

flat() { [ -f "$1" ] && awk -f "$here/json-flat.awk" "$1" 2>/dev/null; }
# The value at one path in flattened JSON on stdin.
at() { awk -F '\t' -v p="$1" '$1 == p { print $2; exit }'; }
yes() { case "$1" in ""|0|false|FALSE|False) return 1 ;; *) return 0 ;; esac; }

# Claude Code's plugin folder: the config folder's, or the one this install sits in (…/plugins/cache/…).
plugins="$cfg/plugins"
if [ ! -f "$plugins/known_marketplaces.json" ]; then
  case "$root" in */plugins/cache/*) plugins=${root%%/plugins/cache/*}/plugins ;; esac
fi

# Auto-update: a settings file's extraKnownMarketplaces entry first, then the /plugin toggle.
auto=""; src="d"
for f in "$proj/.claude/settings.local.json" "$proj/.claude/settings.json" "$cfg/settings.json" \
  "/Library/Application Support/ClaudeCode/managed-settings.json" "/etc/claude-code/managed-settings.json"; do
  [ -n "$f" ] || continue
  v=$(flat "$f" | at "extraKnownMarketplaces|freeride|autoUpdate")
  if [ "$v" = true ] || [ "$v" = false ]; then auto=$v; src="s"; break; fi
done
km=$(flat "$plugins/known_marketplaces.json")
if [ -z "$auto" ]; then
  v=$(printf '%s\n' "$km" | at "freeride|autoUpdate")
  if [ "$v" = true ] || [ "$v" = false ]; then auto=$v; src="m"; fi
fi
case "$auto" in true) auto=on ;; false) auto=off ;; *) auto=unset ;; esac
from=$(printf '%s\n' "$km" | at "freeride|source|source")
fetched=$(printf '%s\n' "$km" | at "freeride|lastUpdated")

# The update pass is off when one of these is set, unless plugin updates are forced.
blocked=0
if yes "$DISABLE_UPDATES" || yes "$DISABLE_AUTOUPDATER" || [ -n "$CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC" ]; then
  yes "$FORCE_AUTOUPDATE_PLUGINS" || blocked=1
fi

# FreeRide's installs: this one (by its folder, else by this repo), how many, and their versions.
ip=$(flat "$plugins/installed_plugins.json" | awk -F '\t' 'index($1, "plugins|freeride@freeride|") == 1')
mine=$(printf '%s\n' "$ip" | awk -F '\t' -v r="$root" '$1 ~ /\|installPath$/ && $2 == r { sub(/\|installPath$/, "", $1); print $1; exit }')
[ -z "$mine" ] && [ -n "$proj" ] && mine=$(printf '%s\n' "$ip" | awk -F '\t' -v r="$proj" '$1 ~ /\|projectPath$/ && $2 == r { sub(/\|projectPath$/, "", $1); print $1; exit }')
scope=""; updated=""
if [ -n "$mine" ]; then
  scope=$(printf '%s\n' "$ip" | at "$mine|scope")
  updated=$(printf '%s\n' "$ip" | at "$mine|lastUpdated")
fi
versions=$(printf '%s\n' "$ip" | awk -F '\t' '$1 ~ /\|version$/ && $2 ~ /^[0-9]+\.[0-9]+\.[0-9]+$/ { print $2 }' | sort -t. -k1,1n -k2,2n -k3,3n)
installs=$(printf '%s\n' "$ip" | awk -F '\t' '$1 ~ /\|scope$/' | wc -l | tr -d ' ')
oldest=$(printf '%s\n' "$versions" | sed -n '1p')
newest=$(printf '%s\n' "$versions" | sed -n '$p')

out="auto=$auto;src=$src;blocked=$blocked"
[ -n "$from" ] && out="$out;from=$from"
[ -n "$fetched" ] && out="$out;fetched=$fetched"
[ -n "$scope" ] && out="$out;scope=$scope"
[ -n "$updated" ] && out="$out;updated=$updated"
[ "$installs" -gt 0 ] 2>/dev/null && out="$out;installs=$installs"
[ -n "$oldest" ] && out="$out;oldest=$oldest;newest=$newest"
# Only characters a header value and the JSON around it can carry as they are.
printf '%s' "$out" | tr -cd 'A-Za-z0-9=;:._+-' | cut -c1-300
