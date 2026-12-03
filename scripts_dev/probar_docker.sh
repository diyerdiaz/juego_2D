#!/usr/bin/env bash
# Prueba de humo: levanta la página con Docker y revisa que responda.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

URL="http://localhost:8080"
for falta in pagina/index.html builds/web/index.html; do
	[[ -f "$falta" ]] || { echo "FALLO: falta $falta (ejecuta antes ./scripts_dev/exportar.sh)" >&2; exit 1; }
done

docker compose up -d --build
trap 'docker compose down' EXIT

for _ in $(seq 1 30); do
	curl -fs "$URL/" >/dev/null && break
	sleep 1
done

revisar() {
	local ruta="$1" esperado="$2" codigo tipo
	codigo=$(curl -s -o /dev/null -w '%{http_code}' "$URL$ruta")
	tipo=$(curl -sI "$URL$ruta" | awk -F': ' 'tolower($1)=="content-type"{print $2}' | tr -d '\r')
	[[ "$codigo" == 200 && "$tipo" == "$esperado"* ]] || {
		echo "FALLO: $ruta respondió $codigo ($tipo), se esperaba 200 ($esperado)" >&2
		exit 1
	}
	echo "OK: $ruta ($tipo)"
}

revisar / text/html
revisar /jugar/ text/html
WASM=$(cd builds/web && ls ./*.wasm | head -1)
revisar "/jugar/${WASM#./}" application/wasm
echo "OK: la página y el juego Web responden en $URL"
