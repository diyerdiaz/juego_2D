#!/usr/bin/env bash
# Prueba de humo: levanta la página con Docker y revisa que responda.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

URL="http://localhost:8056"
docker build -t noches-de-diciembre-pagina:prueba .
docker run -d --rm --name noches-de-diciembre-prueba -p 8056:8056 noches-de-diciembre-pagina:prueba
trap 'docker stop noches-de-diciembre-prueba >/dev/null' EXIT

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
revisar /jugar/index.wasm application/wasm
echo "OK: la página y el juego Web responden en $URL"
