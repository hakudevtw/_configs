# bw-env: load the Bitwarden folder "env" into THIS terminal session.
# `bw-env work` loads the folder "env-work" instead (work keys stay out of personal terminals).
# Each item in the folder is one variable: item name = variable name, password field = value.
# The values are never written to disk or printed; closing the window drops them. Only the Bitwarden session key is kept, in
# the macOS Keychain (service "bw-env"), so a new terminal reuses it while the vault stays unlocked instead of asking again.
# The CLI's session has no timeout of its own: `bw lock` (or `bw logout`) ends it, and the next run asks once.
# It reads Bitwarden's local copy and syncs it in the background afterwards, so a change shows from the run after next.
# Sourced from configs/zshrc.

bw-env() {
  command -v bw >/dev/null 2>&1 || { echo "bw not found (brew install bitwarden-cli)" >&2; return 1; }
  command -v jq >/dev/null 2>&1 || { echo "jq not found (brew install jq)" >&2; return 1; }

  # printf is a builtin and `security -i` reads its command from stdin, so the key never shows in a process list.
  _bw_env_keep() {
    printf 'add-generic-password -U -s bw-env -a "%s" -w "%s"\n' "$USER" "$BW_SESSION" | security -i >/dev/null 2>&1
    security find-generic-password -s bw-env -a "$USER" >/dev/null 2>&1 \
      || echo "bw-env: could not keep the session in the Keychain; a new terminal will ask again" >&2
  }

  # Every `bw` call costs two seconds or more. With the folder's id remembered (an id, not a secret), one call lists its items
  # and proves the key (this shell's, else the kept one) at once; the folders are listed only when that fails.
  local folder="env${1:+-$1}" folder_id items folders synced=
  local idfile="${XDG_CACHE_HOME:-$HOME/.cache}/bw-env/$folder"
  [ -n "$BW_SESSION" ] || BW_SESSION="$(security find-generic-password -s bw-env -a "$USER" -w 2>/dev/null)"
  export BW_SESSION
  folder_id="$(cat "$idfile" 2>/dev/null)"
  if [ -z "$folder_id" ] || ! items="$(bw list items --folderid "$folder_id" --nointeraction 2>/dev/null)" || [ "$items" = "[]" ]; then
    if ! folders="$(bw list folders --nointeraction 2>/dev/null)"; then
      if [ "$(bw status 2>/dev/null | jq -r '.status // "unauthenticated"')" = unauthenticated ]; then
        BW_SESSION="$(bw login --raw)" || return 1
      else
        BW_SESSION="$(bw unlock --raw)" || return 1
      fi
      # Without a terminal `bw unlock` can fail and still exit 0: never keep, or go on with, an empty key.
      [ -n "$BW_SESSION" ] || { echo "bw-env: Bitwarden did not unlock" >&2; return 1; }
      export BW_SESSION
      _bw_env_keep
      bw sync >/dev/null 2>&1 && synced=1
      folders="$(bw list folders 2>/dev/null)"
    fi
    folder_id="$(jq -r --arg f "$folder" '.[] | select(.name == $f) | .id' <<<"$folders" | head -1)"
    if [ -z "$folder_id" ]; then
      echo "No Bitwarden folder named '$folder'. Create it in the app and add one item per variable." >&2
      return 1
    fi
    mkdir -p "${idfile:h}" && print -r -- "$folder_id" >"$idfile"
    items="$(bw list items --folderid "$folder_id" 2>/dev/null)"
  fi

  local name value loaded=()
  while IFS=$'\t' read -r name value; do
    if [[ ! "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
      echo "skipped '$name': not a valid variable name" >&2
      continue
    fi
    export "$name=$value"
    loaded+=("$name")
  done < <(jq -r '.[] | select(.login.password != null) | "\(.name)\t\(.login.password)"' <<<"$items")

  if [ ${#loaded[@]} -eq 0 ]; then
    echo "The '$folder' folder has no items with a password yet." >&2
    return 1
  fi
  export BW_ENV_FOLDER="$folder"
  echo "Loaded: ${loaded[*]}"
  # Refresh the local copy for next time without waiting: a change made in Bitwarden shows from the next run (or run `bw sync`).
  [ -n "$synced" ] || { bw sync >/dev/null 2>&1 &! }
}
