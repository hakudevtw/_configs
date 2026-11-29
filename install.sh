#!/usr/bin/env bash
# Install everything on a new machine. One script per feature area.
#
# Before the first run: install Homebrew. The first run asks for the machine profile (work or personal) and
# saves it to ~/.config/_configs/profile; to set it by hand:
#   mkdir -p ~/.config/_configs && echo work > ~/.config/_configs/profile   # or: personal
#
# Usage: ./install.sh

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib/common.sh
source "$ROOT/scripts/lib/common.sh"

info "Running install..."

# Ask once which machine this is; the answer picks Brewfile.<profile> and whether the work account gets ~/.claude-work.
if [ -z "$(machine_profile)" ] && [ -t 0 ]; then
  read -r -p "Which machine is this? work = company Mac, personal = your own Mac [work/personal]: " answer
  case "$answer" in
    work|personal) mkdir -p "$HOME/.config/_configs" && echo "$answer" > "$HOME/.config/_configs/profile" ;;
    *) warn "Not saved: answer work or personal" ;;
  esac
fi

if [ -f "$HOME/.config/_configs/profile" ]; then
  "$ROOT/scripts/brew-install.sh"
else
  warn "No machine profile at ~/.config/_configs/profile; skipping Homebrew apps (see README)"
fi

"$ROOT/scripts/install-shell.sh"
"$ROOT/scripts/link-terminal-config.sh"
"$ROOT/scripts/link-agent-config.sh"
"$ROOT/scripts/install-claude-code.sh"

echo
ok "Install complete"
