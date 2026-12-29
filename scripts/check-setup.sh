#!/usr/bin/env bash
# List what is still missing on this computer. Changes nothing.
#
# Usage: ./scripts/check-setup.sh

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
source "$SCRIPT_DIR/lib/common.sh"
export PATH="$HOME/.local/bin:$PATH"

TODO=0
check() { # <label> <how to fix it> <command...>
  local label=$1 fix=$2
  shift 2
  if "$@" >/dev/null 2>&1; then ok "$label"; else warn "$label → $fix"; TODO=$((TODO + 1)); fi
}
work_login() { [ "$(CLAUDE_CONFIG_DIR="$CLAUDE_WORK_DIR" claude auth status --json 2>/dev/null | jq -r .loggedIn)" = true ]; }
work_plugins() {
  jq -e -n --slurpfile s "$CLAUDE_WORK_DIR/settings.json" --slurpfile i "$CLAUDE_WORK_DIR/plugins/installed_plugins.json" \
    '[$s[0].enabledPlugins // {} | to_entries[] | select(.value == true and (.key | endswith("@synced") | not)) | .key] - ($i[0].plugins | keys) == []'
}

info "Setup check"
check "GitHub login" "gh auth login" gh auth status
check "Git name and email" "git config --global user.name / user.email" git config --global user.email
check "Claude Code" "scripts/install-claude-code.sh" command -v claude
check "Work keys in the Keychain" "bw-env work" security find-generic-password -s bw-env-env-work -a _names
check "Work settings" "scripts/setup-work-account.sh" test -f "$HOME/.config/_configs/claude-work.settings.json"
check "Work plugins" "scripts/setup-work-account.sh" work_plugins
check "Work account login" "CLAUDE_CONFIG_DIR=\"$CLAUDE_WORK_DIR\" claude auth login" work_login
check "Orca" "brew install --cask stablyai/orca/orca" test -d /Applications/Orca.app

echo
info "Not checkable from here, set once in Orca → Settings → Agents → Claude:"
echo "  Environment:  CLAUDE_CONFIG_DIR=$CLAUDE_WORK_DIR"
echo "  Arguments:    remove --dangerously-skip-permissions"
echo "  Permissions:  not Full access"
echo
if [ "$TODO" -eq 0 ]; then ok "Nothing missing"; else warn "$TODO to do (after the →)"; fi
