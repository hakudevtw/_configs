#!/bin/sh
# Rebuild the `work` layout from Herdr's current `main`: a Graph button in the
# tab bar (and cmd-shift-g for it), git-graph in the right panel, and cmd-shift-e
# to open the space's folder in Zed. Run after a Herdr update changes main or
# sheet-tabs. Needs Herdr running and the git-graph mod installed (see TOOLS.md).
#   rebuild-work-layout.sh [name]   (default: work-new; then check it and rename)
set -eu
NAME="${1:-work-new}"
TABS="sheet-tabs-graph"
HOME_DIR="${HERDR_APP_HOME:-$HOME/.config/herdr-app}"
HERE="$(cd "$(dirname "$0")" && pwd)"

for m in git-graph; do
  [ -d "$HOME_DIR/mods/$m" ] || { echo "$m is not installed in $HOME_DIR/mods" >&2; exit 1; }
done
[ ! -e "$HOME_DIR/layouts/$NAME.json" ] || { echo "layout $NAME already exists" >&2; exit 1; }

# The tab bar clone is shared by every layout built here: replace it with a fresh one.
if [ -d "$HOME_DIR/mods/$TABS" ]; then
  mv "$HOME_DIR/mods/$TABS" "$HOME_DIR/mods/$TABS.old-$(date +%Y%m%d%H%M%S)"
fi
herdr-app do mod.clone "{\"name\":\"sheet-tabs\",\"as\":\"$TABS\"}" >/dev/null
patch -p1 -N -d "$HOME_DIR/mods" < "$HERE/sheet-tabs-graph.patch"

# layout.clone also switches to the new layout.
herdr-app do layout.clone "{\"name\":\"main\",\"as\":\"$NAME\"}" >/dev/null
python3 -I - "$HOME_DIR/layouts/$NAME.json" "$TABS" <<'EOF'
import json, sys
path, tabs = sys.argv[1], sys.argv[2]
layout = json.load(open(path))
done = {"tabs": False, "graph": False}
def walk(node):
    if isinstance(node, dict):
        if node.get("content", {}).get("mod") == "sheet-tabs":
            node["content"]["mod"] = tabs
            done["tabs"] = True
        if node.get("id") == "panel-body" and node.get("type") == "stack":
            node["children"].append({"id": "graph", "type": "block", "content": {"mod": "git-graph"}})
            done["graph"] = True
        for v in node.values():
            walk(v)
    elif isinstance(node, list):
        for v in node:
            walk(v)
walk(layout)
missing = [k for k, v in done.items() if not v]
if missing:
    sys.exit(f"main changed shape, not found: {missing}")
json.dump(layout, open(path, "w"), indent=2, ensure_ascii=False)
EOF

# cmd-shift-g toggles the Graph panel, cmd-shift-e opens the space in Zed, in the `work`
# layout (keys.json is the person's own file).
python3 -I - "$HOME_DIR/keys.json" "$TABS" <<'EOF'
import json, sys
path, tabs = sys.argv[1], sys.argv[2]
keys = json.load(open(path))
section = keys.setdefault("layout:work", {})
want = {"cmd-shift-g": f"{tabs}.graph", "cmd-shift-e": f"{tabs}.zed"}
if any(section.get(k) != v for k, v in want.items()):
    section.update(want)
    json.dump(keys, open(path, "w"), indent=2, ensure_ascii=False)
EOF

(cd "$HOME_DIR" && herdr-app check "mods/$TABS/main.js" && herdr-app check ./mods/git-graph)
herdr-app do layout.switch "{\"name\":\"$NAME\"}" >/dev/null
echo "Built and switched to $NAME. Old tab bar, if any, kept as mods/$TABS.old-*."
