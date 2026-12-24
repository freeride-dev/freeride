#!/bin/sh
# FreeRide Hooks for Codex on a computer: short reminders to log work in
# FreeRide. It prints text for the agent, never blocks a tool, changes nothing
# in the project and sends nothing anywhere.
#
#   freeride-hooks.sh start | before | after     (Codex's hook input on stdin)
#
# The connection and the skills come from FreeRide in OpenAI's directory. Codex
# keeps that connection's calls encrypted in its chat file, so this notes them as
# they happen instead, whichever connection made them, in a small folder per
# conversation: ~/.freeride/codex/<conversation>/
#   used     FreeRide's work tools ran in this conversation
#   begun    begin_work ran since work was last logged
#   edits    file changes since work was last logged
#   asked    the number of file changes at the last "log it" reminder
#   checked  the same, at the last one after a build or test
#   told     the first-change reminder was given since work was last logged
#   session  FreeRide's session, to go back to after compaction
#
# Every change to this plugin makes Codex ask people to trust it again, and
# until they do its hooks don't run. So keep this short, and keep out of it
# anything that may change: wording that does belongs in FreeRide's server.
# Plain sh, sed, grep: nothing to install. Tests: scripts/codex-hooks-test.py.

[ -n "$HOME" ] || exit 0
event=$1
input=$(cat)

# One of Codex's own fields. They come first in the input, before the tool's.
field() {
  printf '%s' "$input" | head -c 6000 | grep -oE "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | head -n 1 \
    | sed -E 's/^"[^"]*"[[:space:]]*:[[:space:]]*"//; s/"$//'
}
conversation=$(field session_id | tr -cd 'A-Za-z0-9_-')
[ -n "$conversation" ] || exit 0
states="$HOME/.freeride/codex"
state="$states/$conversation"
remember() { mkdir -p "$state" 2>/dev/null && printf '%s' "$2" > "$state/$1" 2>/dev/null; }
number() { n=$(cat "$state/$1" 2>/dev/null); case "$n" in ''|*[!0-9]*) echo 0 ;; *) echo "$n" ;; esac; }
umask 077

# This folder's .freeride.json, or the nearest one above it, up to the git root.
top=$(git rev-parse --show-toplevel 2>/dev/null)
link=""
d=$(pwd -P)
while :; do
  [ -f "$d/.freeride.json" ] && link="$d/.freeride.json" && break
  { [ -z "$top" ] || [ "$d" = "$top" ] || [ "$d" = "/" ]; } && break
  d=$(dirname "$d")
done

if [ "$event" = "start" ]; then
  # Conversations nobody has touched in a month.
  [ -d "$states" ] && find "$states" -mindepth 1 -maxdepth 1 -type d -mtime +30 -exec rm -rf {} + 2>/dev/null

  if [ -n "$link" ]; then
    project=$(sed -n 's/.*"project"[[:space:]]*:[[:space:]]*"\([0-9a-fA-F-]\{36\}\)".*/\1/p' "$link" | head -n 1)
    [ -n "$project" ] && echo "This repo is linked to FreeRide project $project. Pass this id as project_id to start_session (and to other FreeRide tools if FreeRide asks which project). FreeRide Hooks are on."
  elif [ -n "$top" ]; then
    # A git repo that isn't linked: offer it once per repo, ever. The full
    # plugin keeps its note in the same place, so nobody is asked twice.
    seen="$HOME/.freeride/offered/$(printf '%s' "$top" | cksum | cut -d' ' -f1)"
    if [ ! -f "$seen" ] && mkdir -p "$HOME/.freeride/offered" 2>/dev/null && printf '%s\n' "$top" > "$seen" 2>/dev/null; then
      echo "This repo isn't linked to a FreeRide project yet (no .freeride.json). FreeRide is the user's project workspace. If you have FreeRide's tools, then once, at the end of your first reply (after doing what the user asked, not instead of it), offer in one short line to link it. First call list_projects and pick the project whose name best matches this folder (\"$(basename "$top")\") or the work, e.g. \"This folder isn't linked to FreeRide yet. Is it <project>? I can link it so your work here is tracked automatically.\" Their choices: that project, another one, a new project, or not this folder. If they agree, use the freeride-setup skill. If no project fits or they say no, drop it and don't ask again. Until the repo is linked or the user names a project, don't log work to FreeRide."
    fi
  fi

  if [ "$(field source)" = "compact" ] && { [ -n "$link" ] || [ -f "$state/used" ]; }; then
    session=$(cat "$state/session" 2>/dev/null)
    if [ -n "$session" ]; then
      echo "Context was compacted. This conversation is on FreeRide session $session: call start_session with session_id $session to reload your orientation and continue it. If it returns open_work_bracket, you were mid-work on an area: call begin_work to reload its context before continuing."
    else
      echo "Context was compacted. Call start_session to reload your orientation and project context. If it returns open_work_bracket, you were mid-work on an area: call begin_work to reload its context before continuing."
    fi
  fi
  exit 0
fi

tool=$(field tool_name)

# FreeRide's own calls: mcp__codex_apps__freeride__<tool> from the directory,
# mcp__freeride__<tool> from a connection someone added.
case "$tool" in
  mcp__*freeride*)
    [ "$event" = "after" ] || exit 0
    case "$input" in *\"tool_response\"*) reply=${input#*\"tool_response\"} ;; *) reply="" ;; esac
    printf '%s' "$reply" | head -c 4000 | grep -qE '"isError"[[:space:]]*:[[:space:]]*true' && exit 0
    case "$tool" in
      *start_session|*complete_work|*log_iteration) rm -f "$state/begun" "$state/edits" "$state/asked" "$state/checked" "$state/told" ;;
      *begin_work) remember begun 1 ;;
      *) exit 0 ;;
    esac
    remember used 1
    case "$tool" in
      *start_session|*complete_work)
        session=$(printf '%s' "$reply" | grep -oE 'session_id.{0,50}' | head -n 1 | grep -oE '[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}')
        [ -n "$session" ] && remember session "$session" ;;
    esac
    exit 0 ;;
esac

# Everything below speaks only in FreeRide projects, or once FreeRide has been
# used in this conversation. Also not beside a hand-made copy of these hooks.
[ -n "$link" ] || [ -f "$state/used" ] || exit 0
grep -qs "pre-edit-freeride-nudge.sh" "$(dirname "${link:-$PWD/x}")/.codex/hooks.json" && exit 0

say() {
  printf '{"hookSpecificOutput":{"hookEventName":"%s","additionalContext":"%s"}}\n' "$1" "$2"
  exit 0
}

# Did this change files? The edit tools do; a shell command does when it writes
# one (sed -i, tee, git apply, a script that opens a file for writing, or a
# redirect into a source file, so not > /dev/null, 2>&1 or a log).
command=""
changed=""
if [ "$tool" = "Bash" ]; then
  command=$(printf '%s' "$input" | tr '\n' ' ' | sed -nE 's/^.*"tool_input"[[:space:]]*:[[:space:]]*\{[^{}]*"command"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)".*$/\1/p' | sed -e 's/\\n/ /g' -e 's/\\t/ /g' -e 's/\\"/"/g' -e 's/\\\\/\\/g')
  printf '%s' "$command" | grep -qE "sed -i|perl -[a-z]*i|tee |cat >|[^0-9&>]>>? ?[A-Za-z0-9_./~-]+\.(ts|tsx|js|jsx|mjs|cjs|css|scss|md|mdx|json|py|sh|sql|go|rs|rb|swift|kt|java|html|yml|yaml|toml)([^A-Za-z0-9]|$)|open\([^)]*w[+]?[\\]?[\"']|write_text\(|writeFile|git apply" && changed=1
else
  changed=1
fi

if [ "$event" = "before" ]; then
  # The first change since work was last logged, with no begin_work.
  [ -n "$changed" ] || exit 0
  [ -f "$state/begun" ] || [ -f "$state/told" ] || [ "$(number edits)" -gt 0 ] && exit 0
  remember told 1
  say PreToolUse "This work belongs to a FreeRide project. What you track now is the context the next session starts with. For substantial work on an area, begin_work(area_id) loads the context you need before coding. For smaller changes, complete_work(area_id, summary) after you're done is enough. You decide which fits."
fi

edits=$(number edits)
if [ -n "$changed" ]; then
  edits=$((edits + 1))
  remember edits "$edits"
fi

if [ -n "$command" ]; then
  # Only the command's own words count, not quoted text (a commit message, a
  # search). Codex doesn't tell hooks whether a command worked, so neither
  # reminder says it did.
  words=$(printf '%s' "$command" | sed -E "s/'[^']*'//g; s/\"[^\"]*\"//g")
  B='(^|[[:space:];&|(])'
  E='($|[[:space:];&|):])'
  if printf '%s' "$words" | grep -qiE "${B}(git[[:space:]]+push|(fly|flyctl) deploy|vercel +(--prod|deploy|--prebuilt)|npm publish|gh release create|wrangler (deploy|publish)|netlify deploy|firebase deploy|supabase (db push|functions deploy))${E}" \
    && ! printf '%s' "$words" | grep -qE -- '--dry-run'; then
    say PostToolUse "If that push, deploy or release went out and FreeRide is waiting on it (a deploy, a release, the user's OK), close those waits now: save(waiting_closed: [{id or on, note}]), with a note saying what went out. The open ones are in waiting_on from start_session or catch_up."
  fi
  if [ "$edits" -gt "$(number checked)" ] && printf '%s' "$words" | grep -qiE "${B}(build|test|compile|check|lint|tsc|make|pytest|jest|vitest|rspec|gradle|mvn)${E}"; then
    remember checked "$edits"
    remember asked "$edits"
    say PostToolUse "You checked your work, and some of it isn't logged in FreeRide yet. If the check passed, this is the natural moment: call complete_work(area_id, summary) to record what you built."
  fi
fi

# Three changes that aren't logged since the last reminder.
if [ -n "$changed" ] && [ $((edits - $(number asked))) -ge 3 ]; then
  remember asked "$edits"
  say PostToolUse "You made several changes that aren't logged in FreeRide. Do they represent meaningful progress that future sessions should understand? New work, significant implementations, architectural changes and important refactors warrant complete_work(area_id, summary). Small UI tweaks, typo fixes and minor adjustments do not. If this was substantial work, log it now."
fi
exit 0
