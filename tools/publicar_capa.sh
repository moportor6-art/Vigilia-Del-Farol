#!/usr/bin/env bash
# Capa de actualización sin reinstalar. Uso: tools/publicar_capa.sh VERSION "Novedades" CARPETA_SALIDA [plataformas]
# Compara con builds/base/base-<APP_MIN>-<plataforma>.pck. Luego se copia la salida a vigilia/ del repo público.
set -euo pipefail
cd "$(dirname "$0")/.."
VER="$1"; NOTAS="$2"; OUT="$3"; PLATS="${4:-android windows}"
APP_MIN="${APP_MIN:-$(sed -n 's/.*BASE_VERSION := "\(.*\)"/\1/p' scripts/updater.gd)}"
declare -A PRE=([android]=Android [windows]=Windows [linux]=Windows)
bash tools/paquete.sh; rm -rf /tmp/mapas_fuera /tmp/apk_fuera; trap 'mv /tmp/mapas_fuera/mapa_* modelos/ 2>/dev/null; mv /tmp/apk_fuera iconos/apk 2>/dev/null; mv /tmp/icon_fuera/* . 2>/dev/null' EXIT; mkdir -p /tmp/mapas_fuera /tmp/icon_fuera; mv modelos/mapa_* /tmp/mapas_fuera/; mv iconos/apk /tmp/apk_fuera; mv icon.png icon.png.import /tmp/icon_fuera/     # los mapas van en su paquete
mkdir -p "$OUT"; CAPAS=""
for p in $PLATS; do
  b="builds/base/base-$APP_MIN-${p/linux/windows}.pck"; [ -f "$b" ] || { echo "Falta $b"; exit 1; }
  f="capa-$VER-$p.pck"; rm -f "$OUT"/capa-*-"$p".pck
  godot --headless --path . --export-patch "${PRE[$p]}" "$(realpath "$OUT")/$f" --patches "$PWD/$b" >/dev/null 2>&1
  CAPAS+="\"$p\": {\"file\": \"$f\", \"size\": $(stat -c %s "$OUT/$f"), \"md5\": \"$(md5sum "$OUT/$f" | cut -d' ' -f1)\"},"
  echo "$p: $(($(stat -c %s "$OUT/$f")/1024)) KB"
done
URL=https://github.com/moportor6-art/McDungeon2-Survivor/raw/vigilia-cubos/builds
cat > "$OUT/manifest.json" <<JSON
{"latest": "$VER", "app_min": "$APP_MIN",
 "app_url": {"android": "$URL/android/Vigilia-$APP_MIN.apk", "windows": "$URL/windows/$APP_MIN.zip"},
 "notes": "$NOTAS", "layers": {"$VER": {${CAPAS%,}}}}
JSON
python3 -m json.tool "$OUT/manifest.json" >/dev/null && echo "Manifiesto listo"
