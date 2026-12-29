#!/usr/bin/env bash
# Build ~/.claude-work/settings.json (the work account) from the shared settings plus the machine overlay.
#
#   agent-skills/settings.json                       shared, in git
#   ~/.config/_configs/claude-work.settings.json     work plugin, options and hooks, not in git
#
# The overlay wins on a clash, except hooks: both lists are kept, the shared ones first.
# A value in the overlay may start with $HOME/, so one overlay fits computers with different user names.
# Run it after changing either file; new sessions pick it up.
#
# Usage: ./scripts/sync-work-settings.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

OVERLAY="$HOME/.config/_configs/claude-work.settings.json"
TARGET="$CLAUDE_WORK_DIR/settings.json"

[ -f "$OVERLAY" ] || { err "Missing $OVERLAY (README: 公司帳號)"; exit 1; }
mkdir -p "$CLAUDE_WORK_DIR"

# Written beside the target and moved, so a failed merge leaves the old settings in place.
tmp="$(mktemp "$TARGET.XXXXXX")"
trap 'rm -f "$tmp"' EXIT
jq -s --arg home "$HOME" '
  .[0] as $shared
  | (.[1] | walk(if type == "string" and startswith("$HOME/") then $home + .[5:] else . end)) as $work
  | ($shared * $work)
  | .hooks = reduce (($work.hooks // {}) | to_entries[]) as $e
      ($shared.hooks // {}; .[$e.key] = ((.[$e.key] // []) + $e.value))
' "$AGENT_SKILLS_ROOT/settings.json" "$OVERLAY" >"$tmp"
mv "$tmp" "$TARGET"
