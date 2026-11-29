# bw-env: load the Bitwarden folder "env" into THIS terminal session.
# `bw-env work` loads the folder "env-work" instead (work keys stay out of personal terminals).
# Each item in the folder is one variable: item name = variable name, password field = value.
# Nothing is written to disk and values are never printed; closing the window drops them.
# Sourced from configs/zshrc.

bw-env() {
  command -v bw >/dev/null 2>&1 || { echo "bw not found (brew install bitwarden-cli)" >&2; return 1; }
  command -v jq >/dev/null 2>&1 || { echo "jq not found (brew install jq)" >&2; return 1; }

  local state
  state="$(bw status 2>/dev/null | jq -r '.status // "unauthenticated"')"
  case "$state" in
    unauthenticated) BW_SESSION="$(bw login --raw)" || return 1 ;;
    unlocked) [ -n "$BW_SESSION" ] || BW_SESSION="$(bw unlock --raw)" || return 1 ;;
    *) BW_SESSION="$(bw unlock --raw)" || return 1 ;;
  esac
  export BW_SESSION

  bw sync >/dev/null 2>&1

  local folder="env${1:+-$1}" folder_id
  folder_id="$(bw list folders 2>/dev/null | jq -r --arg f "$folder" '.[] | select(.name == $f) | .id' | head -1)"
  if [ -z "$folder_id" ]; then
    echo "No Bitwarden folder named '$folder'. Create it in the app and add one item per variable." >&2
    return 1
  fi

  local name value loaded=()
  while IFS=$'\t' read -r name value; do
    if [[ ! "$name" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
      echo "skipped '$name': not a valid variable name" >&2
      continue
    fi
    export "$name=$value"
    loaded+=("$name")
  done < <(bw list items --folderid "$folder_id" 2>/dev/null \
    | jq -r '.[] | select(.login.password != null) | "\(.name)\t\(.login.password)"')

  if [ ${#loaded[@]} -eq 0 ]; then
    echo "The '$folder' folder has no items with a password yet." >&2
    return 1
  fi
  export BW_ENV_FOLDER="$folder"
  echo "Loaded: ${loaded[*]}"
}
