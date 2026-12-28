#!/bin/bash
# Exporta el juego y deja en pagina/ los archivos listos para subir. GODOT=ruta al ejecutable
set -e; cd "$(dirname "$0")/.."; mkdir -p web pagina; touch web/.gdignore pagina/.gdignore
rm -f pagina/juego*.bin; cp export_presets.cfg web/ajustes.cfg; trap 'cp web/ajustes.cfg export_presets.cfg' EXIT
lote() { # letra, ordenador, movil
  sed "s#for_desktop=.*#for_desktop=$2#; s#for_mobile=.*#for_mobile=$3#" web/ajustes.cfg > export_presets.cfg
  "$GODOT" --headless --export-release Web 2>&1 | grep -iE 'error' || true
  gzip -6 -n -c web/index.pck | split -b 24M -d -a 1 --additional-suffix=.bin - "pagina/juego_$1"
}
lote s true false; lote e false true
[ -s pagina/motor.bin ] || gzip -6 -n -c web/index.wasm > pagina/motor.bin
cp web/index.js web/index.audio*.js pagina/
datos() { echo "{ partes: [$(cd pagina; ls juego_$1*.bin | sed "s/.*/'&'/" | paste -sd,)], total: $(cat pagina/motor.bin pagina/juego_$1*.bin | wc -c) }"; }
sed "s/__S__/$(datos s)/; s/__E__/$(datos e)/" herramientas/pagina.html > pagina/index.html
ls -l pagina | awk 'NR>1{print $5,$9}'
