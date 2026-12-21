#!/bin/bash
set -eu
cd "$(dirname "$0")"
export HOME="$(mktemp -d)"
trap 'rm -rf -- "$HOME"' EXIT
mkdir -p "$HOME/.config/omarchy/extensions"
m="$HOME/.config/omarchy/extensions/omarchy-menu.jsonc"
printf '{\n  // preserve this\n  "example": {"label":"Example"}\n}\n' > "$m"
cp "$m" "$HOME/before"
python3 setup.py check --widgets
python3 setup.py install --widgets
if python3 setup.py install 2>/dev/null; then exit 1; fi
sed '/^ *\/\//d' "$m" | python3 -m json.tool >/dev/null
python3 setup.py remove
cmp "$m" "$HOME/before"
