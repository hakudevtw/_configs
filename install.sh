#!/usr/bin/env bash
# Set up a Mac: new, or already in use. Safe to run again: what is installed is skipped, and a config file that
# was here before is moved to ~/.config/_configs/backup before a link takes its place.
# One script per feature area; a step that fails does not stop the next ones, and the end lists what is missing.
#
# The first run asks for the machine profile (work or personal), which picks the apps, and saves it to
# ~/.config/_configs/profile.
#
# Usage: ./install.sh

set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=scripts/lib/common.sh
source "$ROOT/scripts/lib/common.sh"

FAILED=()
step() { # <script name>
  echo
  info "=== $1"
  "$ROOT/scripts/$1" || { err "$1 failed; going on"; FAILED+=("$1"); }
}

# Ask once which machine this is; the answer picks Brewfile.<profile>.
if [ -z "$(machine_profile)" ] && [ -t 0 ]; then
  read -r -p "Which machine is this? It picks the apps. work = company Mac, personal = your own Mac [work/personal]: " answer
  case "$answer" in
    work|personal) mkdir -p "$HOME/.config/_configs" && echo "$answer" > "$HOME/.config/_configs/profile" ;;
    *) warn "Not saved: answer work or personal" ;;
  esac
fi

if ! command -v brew >/dev/null 2>&1; then
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [ -x "$b" ] && eval "$("$b" shellenv)" && break
  done
fi
command -v brew >/dev/null 2>&1 || { err "Install Homebrew first (https://brew.sh), then run this again"; exit 1; }

if [ -n "$(machine_profile)" ]; then
  step brew-install.sh
else
  warn "No machine profile at ~/.config/_configs/profile; skipping Homebrew apps (see README)"
fi

step install-shell.sh
step link-terminal-config.sh
step link-agent-config.sh
step install-claude-code.sh

# ~/.gitconfig must exist: without it git writes its global settings into the shared configs/gitconfig.
touch "$HOME/.gitconfig"

# The work plugin lives in a private repo, so GitHub comes first.
if [ -t 0 ] && ! gh auth status >/dev/null 2>&1; then
  gh auth login || warn "Not logged in to GitHub"
fi
if gh auth status >/dev/null 2>&1 && ! git config --global --get-regexp '^credential.*helper' >/dev/null; then
  gh auth setup-git
fi
step setup-work-account.sh

echo
"$ROOT/scripts/check-setup.sh"
if [ ${#FAILED[@]} -gt 0 ]; then
  err "Failed: ${FAILED[*]}. Fix what the message says and run ./install.sh again."
  exit 1
fi
ok "Install complete"
