#!/usr/bin/env bash
# Corre la suite de GdUnit4 sin abrir el editor.
# Usa $GODOT si está definido; si no, busca "godot" en el PATH.
# En macOS suele ser:
#   export GODOT="/Applications/Godot.app/Contents/MacOS/Godot"
set -euo pipefail
GODOT="${GODOT:-godot}"
cd "$(dirname "$0")"
exec "$GODOT" --headless --path . \
  -s addons/gdUnit4/bin/GdUnitCmdTool.gd -c --ignoreHeadlessMode -a "${1:-tests/}"
