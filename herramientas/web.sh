#!/bin/bash
# Exporta el juego y deja en pagina/ los archivos listos para subir. GODOT=ruta al ejecutable
set -e; cd "$(dirname "$0")/.."; mkdir -p web pagina; touch web/.gdignore pagina/.gdignore
cp export_presets.cfg web/ajustes.cfg; trap 'cp web/ajustes.cfg export_presets.cfg' EXIT
lote() { # letra, ordenador, movil
  sed "s#for_desktop=.*#for_desktop=$2#; s#for_mobile=.*#for_mobile=$3#" web/ajustes.cfg > export_presets.cfg
  "$GODOT" --headless --export-release Web 2>&1 | grep -iE 'error' || true
  mv web/index.pck "web/$1.pck"
}
lote s true false; lote e false true
[ -s pagina/motor.bin ] || gzip -6 -n -c web/index.wasm > pagina/motor.bin
cp web/index.js web/index.audio*.js pagina/
python3 herramientas/repartir_pck.py web/s.pck web/e.pck herramientas/pagina.html pagina
ls -l pagina | awk 'NR>1{print $5,$9}'
