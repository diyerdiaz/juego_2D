#!/usr/bin/env bash
# Verificación única de Noches de Diciembre: importación, tests GUT, lint y formato.
set -euo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROYECTO="$RAIZ/lulo-valley"
GODOT="${GODOT:-godot}"
GDLINT="${GDLINT:-$RAIZ/.venv/bin/gdlint}"
GDFORMAT="${GDFORMAT:-$RAIZ/.venv/bin/gdformat}"
ESCRIPTS=(scripts tests)

echo "==> 1/5 Importación headless"
SALIDA_IMPORT="$("$GODOT" --headless --path "$PROYECTO" --import 2>&1)" || {
	echo "$SALIDA_IMPORT"
	echo "FALLO: la importación terminó con error" >&2
	exit 1
}
if grep -E "SCRIPT ERROR|Parse Error|ERROR:" <<<"$SALIDA_IMPORT"; then
	echo "FALLO: errores de script durante la importación" >&2
	exit 1
fi

echo "==> 2/5 Compilación de scripts (incluye avisos como error)"
"$GODOT" --headless --path "$PROYECTO" -s "$RAIZ/scripts_dev/verificar_scripts.gd"

echo "==> 3/5 Tests GUT"
SALIDA_GUT="$("$GODOT" --headless -d -s --path "$PROYECTO" addons/gut/gut_cmdln.gd -gexit 2>&1)" || {
	echo "$SALIDA_GUT"
	echo "FALLO: hay tests que no pasan" >&2
	exit 1
}
echo "$SALIDA_GUT" | tail -12
if ! grep -qE "Passing Tests +[1-9]" <<<"$SALIDA_GUT"; then
	echo "FALLO: GUT no ejecutó ningún test" >&2
	exit 1
fi

cd "$PROYECTO"
if [[ -x "$GDLINT" && -x "$GDFORMAT" ]]; then
	echo "==> 4/5 gdlint"
	"$GDLINT" "${ESCRIPTS[@]}"
	echo "==> 5/5 gdformat --check"
	"$GDFORMAT" --check "${ESCRIPTS[@]}"
elif [[ "${SALTAR_LINT:-0}" == "1" ]]; then
	echo "AVISO: SALTAR_LINT=1, se omiten lint y formato." >&2
else
	echo "FALLO: gdtoolkit no está instalado (.venv). Instalar:" >&2
	echo "       python3 -m venv .venv && .venv/bin/pip install 'gdtoolkit==4.*'" >&2
	echo "       (o ejecutar con SALTAR_LINT=1 bajo tu responsabilidad)" >&2
	exit 1
fi

echo "OK: todas las verificaciones pasaron"
