#!/bin/bash
# Exporta la app de Android a apk/. GODOT=ruta al ejecutable, LLAVE=almacén de firma, CLAVE=su contraseña.
# Hacen falta la plantilla android_release.apk y, de Ubuntu, java, apksigner y zipalign.
set -e; cd "$(dirname "$0")/.."; mkdir -p apk; touch apk/.gdignore
SDK=${SDK:-$HOME/.cache/sdk-cruce}; mkdir -p "$SDK/platform-tools" "$SDK/build-tools/35.0.0" "$SDK/cmdline-tools"
ln -sf "$(command -v apksigner)" "$SDK/build-tools/35.0.0/apksigner"; ln -sf "$(command -v adb || echo /usr/bin/true)" "$SDK/platform-tools/adb"
J=$(dirname "$(dirname "$(readlink -f "$(command -v java)")")"); E=$HOME/.config/godot/editor_settings-4.5.tres
sed -i '/^export\/android\/\(java\|android\)_sdk_path/d' "$E"
printf 'export/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\n' "$J" "$SDK" >> "$E"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH=$LLAVE GODOT_ANDROID_KEYSTORE_RELEASE_USER=${ALIAS_LLAVE:-cruce} GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=$CLAVE
"$GODOT" --headless --export-release Android apk/cruce-de-caminos.apk
ls -l apk
