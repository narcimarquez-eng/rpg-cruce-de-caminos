#!/bin/bash
# Exporta el juego y deja en pagina/ los archivos listos para subir. GODOT=ruta al ejecutable
set -e; cd "$(dirname "$0")/.."; mkdir -p web pagina; touch web/.gdignore pagina/.gdignore
"$GODOT" --headless --export-release Web 2>&1 | grep -iE 'error' || true
rm -f pagina/juego*.bin; [ -s pagina/motor.bin ] || gzip -6 -n -c web/index.wasm > pagina/motor.bin
gzip -6 -n -c web/index.pck | split -b 24M -d -a 1 --additional-suffix=.bin - pagina/juego
cp web/index.js web/index.audio*.js pagina/
P=$(cd pagina; ls juego*.bin | sed "s/.*/'&'/" | paste -sd,); T=$(cat pagina/*.bin | wc -c)
sed "s/__PARTES__/[$P]/; s/__TOTAL__/$T/" herramientas/pagina.html > pagina/index.html
ls -l pagina | awk 'NR>1{print $5,$9}'
