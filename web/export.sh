#!/usr/bin/env bash
# Ejecutar desde cualquier carpeta. La configuración privada del editor se
# conserva si ya existe. El ZIP solo contiene los archivos de esta exportación.
set -euo pipefail
cd "$(dirname "$0")/.."
godot_bin="${GODOT:-godot}"
if [[ ! -e export_presets.cfg ]]; then
    cp web/preset.cfg export_presets.cfg
fi
mkdir -p build
touch build/.gdignore
stage="$(mktemp -d "$PWD/build/web.XXXXXX")"
cleanup_web_stage() {
    rm -f "$stage"/index.* "$stage/export.log" "$stage.zip"
    rmdir "$stage"
}
trap cleanup_web_stage EXIT
# Godot puede terminar con código cero aun si un script no compila.
{
    "$godot_bin" --headless --path . --import
    "$godot_bin" --headless --path . --export-release Web "$stage/index.html"
} 2>&1 | tee "$stage/export.log"
if grep -q 'ERROR:' "$stage/export.log"; then exit 1; fi
(
    cd "$stage"
    for file in index.html index.js index.pck index.wasm; do test -s "$file"; done
    zip -q ../"$(basename "$stage")".zip index.*
)
unzip -tq "$stage.zip"
mv "$stage.zip" build/la-capillita-web.zip
echo "build/la-capillita-web.zip"
