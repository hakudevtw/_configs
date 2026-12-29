#!/usr/bin/env bash
# Set up the work account's Claude Code folder (~/.claude-work). Safe to run again: what is there is skipped.
#
#   1. work keys      Bitwarden folder env-work → Keychain (bw-env work; asks for the master password once)
#   2. work settings  Bitwarden note "claude-work.settings.json" → ~/.config/_configs, then merged (sync-work-settings.sh)
#   3. work plugins   every plugin the work settings turn on
#
# Usage:
#   ./scripts/setup-work-account.sh
#   ./scripts/setup-work-account.sh --save   # put this computer's work settings into the Bitwarden note

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"

OVERLAY="$HOME/.config/_configs/claude-work.settings.json"
NOTE="claude-work.settings.json"
FOLDER="env-work"

load_work_keys() { zsh -c 'source "$1" && bw-env work' _ "$CONFIGS_ROOT/configs/bw-env.zsh"; }

# bw-env keeps the unlocked session in the Keychain; one that no longer works is asked for again.
open_vault() {
  BW_SESSION="$(security find-generic-password -s bw-env -a "$USER" -w 2>/dev/null || true)"
  export BW_SESSION
  bw list folders --nointeraction >/dev/null 2>&1 && return 0
  [ -t 0 ] || { err "Bitwarden is locked; run this in a terminal"; return 1; }
  if [ "$(bw status 2>/dev/null | jq -r '.status // "unauthenticated"')" = unauthenticated ]; then
    BW_SESSION="$(bw login --raw)"
  else
    BW_SESSION="$(bw unlock --raw)"
  fi
}

folder_id() { bw list folders --nointeraction | jq -r --arg f "$FOLDER" '.[] | select(.name == $f) | .id' | head -1; }

# The note with that exact name in the work folder, as JSON; empty when there is none.
find_note() {
  local id
  id="$(folder_id)"
  [ -n "$id" ] || { err "No Bitwarden folder named $FOLDER"; return 1; }
  bw list items --folderid "$id" --nointeraction | jq -c --arg n "$NOTE" '[.[] | select(.name == $n and .type == 2)][0] // empty'
}

if [ "${1:-}" = "--save" ]; then
  [ -f "$OVERLAY" ] || { err "Missing $OVERLAY"; exit 1; }
  jq empty "$OVERLAY"
  open_vault
  bw sync >/dev/null
  note="$(find_note)"
  if [ -n "$note" ]; then
    jq --rawfile text "$OVERLAY" '.notes = $text' <<<"$note" | bw encode | bw edit item "$(jq -r .id <<<"$note")" >/dev/null
  else
    jq -n --rawfile text "$OVERLAY" --arg n "$NOTE" --arg f "$(folder_id)" \
      '{type: 2, secureNote: {type: 0}, name: $n, notes: $text, folderId: $f}' | bw encode | bw create item >/dev/null
  fi
  ok "Saved the work settings to the Bitwarden note $NOTE"
  exit 0
fi

# --- 1. Keys ---

if security find-generic-password -s "bw-env-$FOLDER" -a _names >/dev/null 2>&1; then
  ok "Work keys already in the Keychain"
elif [ -t 0 ]; then
  load_work_keys
else
  warn "No work keys in the Keychain: run bw-env work in a terminal"
fi

# --- 2. Settings ---

if [ -f "$OVERLAY" ]; then
  ok "Work settings already here: $OVERLAY"
else
  open_vault
  bw sync >/dev/null
  note="$(find_note)"
  [ -n "$note" ] || { err "No Bitwarden note $NOTE. On the computer that has it, run: scripts/setup-work-account.sh --save"; exit 1; }
  mkdir -p "$(dirname "$OVERLAY")"
  text="$(jq -r .notes <<<"$note")"
  jq empty <<<"$text" || { err "The Bitwarden note $NOTE is not valid JSON"; exit 1; }
  (umask 077 && printf '%s\n' "$text" >"$OVERLAY")
  ok "Work settings from Bitwarden → $OVERLAY"
fi
"$SCRIPT_DIR/sync-work-settings.sh"

# --- 3. Plugins ---

export PATH="$HOME/.local/bin:$PATH"
export CLAUDE_CONFIG_DIR="$CLAUDE_WORK_DIR"
INSTALLED="$CLAUDE_WORK_DIR/plugins/installed_plugins.json"

while IFS= read -r -u 3 plugin; do
  if [ -f "$INSTALLED" ] && jq -e --arg p "$plugin" '.plugins[$p] // empty' "$INSTALLED" >/dev/null; then
    ok "Plugin already installed: $plugin"
    continue
  fi
  market="${plugin##*@}"
  repo="$(jq -r --arg m "$market" '.extraKnownMarketplaces[$m].source.repo // empty' "$OVERLAY")"
  if [ -n "$repo" ]; then
    claude plugin marketplace add "$repo" </dev/null || warn "Could not add the marketplace $market (a private repo needs: gh auth login)"
  fi
  claude plugin install "$plugin" </dev/null
done 3< <(jq -r '.enabledPlugins // {} | to_entries[] | select(.value == true and (.key | endswith("@synced") | not)) | .key' "$OVERLAY")

# `plugin install` writes into settings.json; put the merged version back.
"$SCRIPT_DIR/sync-work-settings.sh"
