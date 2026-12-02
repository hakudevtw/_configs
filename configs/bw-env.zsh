# bw-env: load the Bitwarden folder "env" into THIS terminal session.
# `bw-env work` loads the folder "env-work" instead (work keys stay out of personal terminals).
# Each item in the folder is one variable: item name = variable name, password field = value.
# The values are never printed. Bitwarden stays the source; a copy is kept in the macOS Keychain (service "bw-env-<folder>",
# one entry per variable and "_names" listing them), so a new terminal loads in milliseconds without the `bw` CLI (2–3s a call).
# After loading from that copy it refreshes it from Bitwarden in the background, so a change shows from the next run.
# The Bitwarden session key is kept in the Keychain too (service "bw-env"), so a refresh or a first load needs no password
# until `bw lock` (or `bw logout`). `bw-env --forget [work]` deletes the copy of that folder.
# Sourced from configs/zshrc.

bw-env() {
  command -v bw >/dev/null 2>&1 || { echo "bw not found (brew install bitwarden-cli)" >&2; return 1; }
  command -v jq >/dev/null 2>&1 || { echo "jq not found (brew install jq)" >&2; return 1; }

  local forget=
  [ "$1" = --forget ] && { forget=1; shift; }
  local folder="env${1:+-$1}"
  local svc="bw-env-$folder"
  if [ -n "$forget" ]; then
    _bw_env_forget "$svc"
    echo "Forgot the Keychain copy of '$folder'."
    return 0
  fi

  local vars=
  local names="$(security find-generic-password -s "$svc" -a _names -w 2>/dev/null)"
  if [ -n "$names" ] && _bw_env_from_keychain "$svc" "$names"; then
    _bw_env_export "$folder" || return 1
    # Refresh the copy for next time; it never asks for a password (--nointeraction), it just gives up.
    { _bw_env_fetch "$folder" quiet && _bw_env_store "$svc" } >/dev/null 2>&1 &!
    return 0
  fi

  _bw_env_fetch "$folder" || return 1
  _bw_env_export "$folder" || return 1
  _bw_env_store "$svc"
}

# Sets `vars` (lines of "name<TAB>value") from the Keychain copy; fails if an entry is missing.
_bw_env_from_keychain() {
  local svc="$1" name value out=
  for name in ${=2}; do
    value="$(security find-generic-password -s "$svc" -a "$name" -w 2>/dev/null)" || return 1
    out+="$name"$'\t'"$value"$'\n'
  done
  vars="$out"
}

# Sets `vars` from Bitwarden. `quiet`: sync first and never ask for a password.
_bw_env_fetch() {
  local folder="$1" quiet="$2" folder_id items folders
  local idfile="${XDG_CACHE_HOME:-$HOME/.cache}/bw-env/$folder"
  [ -n "$BW_SESSION" ] || BW_SESSION="$(security find-generic-password -s bw-env -a "$USER" -w 2>/dev/null)"
  export BW_SESSION
  if [ -n "$quiet" ]; then
    bw sync --nointeraction >/dev/null 2>&1 || return 1
  fi
  # With the folder's id remembered (an id, not a secret), one call lists its items and proves the key at once.
  folder_id="$(cat "$idfile" 2>/dev/null)"
  if [ -z "$folder_id" ] || ! items="$(bw list items --folderid "$folder_id" --nointeraction 2>/dev/null)" || [ "$items" = "[]" ]; then
    if ! folders="$(bw list folders --nointeraction 2>/dev/null)"; then
      [ -n "$quiet" ] && return 1
      if [ "$(bw status 2>/dev/null | jq -r '.status // "unauthenticated"')" = unauthenticated ]; then
        BW_SESSION="$(bw login --raw)" || return 1
      else
        BW_SESSION="$(bw unlock --raw)" || return 1
      fi
      # Without a terminal `bw unlock` can fail and still exit 0: never keep, or go on with, an empty key.
      [ -n "$BW_SESSION" ] || { echo "bw-env: Bitwarden did not unlock" >&2; return 1; }
      export BW_SESSION
      # printf is a builtin and `security -i` reads its command from stdin, so the key never shows in a process list.
      printf 'add-generic-password -U -s bw-env -a "%s" -w "%s"\n' "$USER" "$BW_SESSION" | security -i >/dev/null 2>&1
      security find-generic-password -s bw-env -a "$USER" >/dev/null 2>&1 \
        || echo "bw-env: could not keep the session in the Keychain; a new terminal will ask again" >&2
      bw sync >/dev/null 2>&1
      folders="$(bw list folders 2>/dev/null)"
    fi
    folder_id="$(jq -r --arg f "$folder" '.[] | select(.name == $f) | .id' <<<"$folders" | head -1)"
    if [ -z "$folder_id" ]; then
      echo "No Bitwarden folder named '$folder'. Create it in the app and add one item per variable." >&2
      return 1
    fi
    mkdir -p "${idfile:h}" && print -r -- "$folder_id" >"$idfile"
    items="$(bw list items --folderid "$folder_id" 2>/dev/null)" || return 1
  fi
  vars="$(jq -r '.[] | select(.login.password != null) | "\(.name)\t\(.login.password)"' <<<"$items")"$'\n'
}

# Exports `vars` into this shell.
_bw_env_export() {
  local folder="$1" name value loaded=()
  while IFS=$'\t' read -r name value; do
    [ -z "$name" ] && continue
    if [[ ! "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
      echo "skipped '$name': not a valid variable name" >&2
      continue
    fi
    export "$name=$value"
    loaded+=("$name")
  done <<<"$vars"
  if [ ${#loaded[@]} -eq 0 ]; then
    echo "The '$folder' folder has no items with a password yet." >&2
    return 1
  fi
  export BW_ENV_FOLDER="$folder"
  echo "Loaded: ${loaded[*]}"
}

# Keeps `vars` in the Keychain, one entry per variable, written as hex through `security -i` so no value shows in a process
# list. `security -i` takes lines of about 4,000 characters, so a value over 1,900 bytes is not kept and every run uses `bw`.
_bw_env_store() {
  local svc="$1" name value hex names=() old
  old="$(security find-generic-password -s "$svc" -a _names -w 2>/dev/null)"
  while IFS=$'\t' read -r name value; do
    [[ "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || continue
    hex="$(printf '%s' "$value" | xxd -p | tr -d '\n')"
    if [ ${#hex} -gt 3800 ]; then
      echo "bw-env: $name is too long to keep in the Keychain; this folder loads through bw each time" >&2
      _bw_env_forget "$svc"
      return 1
    fi
    printf 'add-generic-password -U -s "%s" -a "%s" -X %s\n' "$svc" "$name" "$hex" | security -i >/dev/null 2>&1 || return 1
    names+=("$name")
  done <<<"$vars"
  for name in ${=old}; do
    (( ${names[(Ie)$name]} )) || security delete-generic-password -s "$svc" -a "$name" >/dev/null 2>&1
  done
  printf 'add-generic-password -U -s "%s" -a _names -w "%s"\n' "$svc" "${names[*]}" | security -i >/dev/null 2>&1
}

_bw_env_forget() {
  local svc="$1" name
  for name in ${=$(security find-generic-password -s "$svc" -a _names -w 2>/dev/null)} _names; do
    security delete-generic-password -s "$svc" -a "$name" >/dev/null 2>&1
  done
}
