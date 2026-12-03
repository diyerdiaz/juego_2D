#!/usr/bin/env bash
# Muestra la página navideña y el juego Web sin Docker, con el servidor que trae Python.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

PUERTO="${PUERTO:-8080}"
DESCARGAS=(noches-de-diciembre-android.apk noches-de-diciembre-windows.zip noches-de-diciembre-linux.zip)
for falta in pagina/index.html builds/web/index.html; do
	[[ -f "$falta" ]] || { echo "FALLO: falta $falta (ejecuta antes ./scripts_dev/exportar.sh)" >&2; exit 1; }
done

SITIO="$(mktemp -d)"
trap 'rm -rf "$SITIO"' EXIT
cp -r pagina/. "$SITIO/"
cp -r builds/web "$SITIO/jugar"
mkdir -p "$SITIO/descargas"
for archivo in "${DESCARGAS[@]}"; do
	[[ -f "builds/$archivo" ]] && cp "builds/$archivo" "$SITIO/descargas/"
done

echo "Abre http://localhost:$PUERTO en tu navegador (Ctrl+C para apagar)."
python3 -m http.server "$PUERTO" --bind 127.0.0.1 --directory "$SITIO"
