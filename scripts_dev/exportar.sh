#!/usr/bin/env bash
# Genera las versiones de Noches de Diciembre para descargar en builds/ (ignorada por git):
#   builds/web/index.html + noches-de-diciembre-web.zip, noches-de-diciembre-windows.zip,
#   noches-de-diciembre-linux.zip y noches-de-diciembre-android.apk
#
# Credenciales de Android (nunca en el repositorio): variables de entorno
#   GODOT_ANDROID_KEYSTORE_RELEASE_PATH / _USER / _PASSWORD
# Si falta alguna se leen de $LULO_CREDENCIALES (por defecto
# ~/.local/share/godot/keystores/lulo-valley-release.txt). Formato del archivo,
# una clave por línea (solo se aceptan esas tres, no se ejecuta nada):
#   GODOT_ANDROID_KEYSTORE_RELEASE_PATH=/ruta/al/keystore
#   GODOT_ANDROID_KEYSTORE_RELEASE_USER=alias
#   GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=contraseña
# El archivo debe tener permisos 600 (chmod 600 archivo).
set -euo pipefail

RAIZ="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PROYECTO="$RAIZ/lulo-valley"
BUILDS="$RAIZ/builds"
GODOT="${GODOT:-godot}"
CREDENCIALES="${LULO_CREDENCIALES:-$HOME/.local/share/godot/keystores/lulo-valley-release.txt}"

fallo() {
	echo "FALLO: $1" >&2
	exit 1
}

comprobar_plantillas() {
	local version dir plantilla
	version="$("$GODOT" --version | cut -d. -f1-3)"
	dir="$(ls -d "${XDG_DATA_HOME:-$HOME/.local/share}"/godot/export_templates/"${version}"* 2>/dev/null | head -1 || true)"
	for plantilla in web_nothreads_release.zip windows_release_x86_64.exe linux_release.x86_64 android_release.apk; do
		[[ -n "$dir" && -f "$dir/$plantilla" ]] ||
			fallo "faltan las plantillas de exportación de Godot $version ($plantilla). Instálalas desde Editor > Administrar plantillas de exportación"
	done
}

cargar_credenciales() {
	[[ -f "$CREDENCIALES" ]] || fallo "faltan las credenciales de Android: define las variables o crea $CREDENCIALES"
	[[ "$(stat -c %a "$CREDENCIALES")" == "600" ]] ||
		fallo "el archivo de credenciales debe tener permisos 600 (chmod 600 $CREDENCIALES)"
	local clave valor
	while IFS='=' read -r clave valor || [[ -n "$clave" ]]; do
		case "$clave" in
		GODOT_ANDROID_KEYSTORE_RELEASE_PATH | GODOT_ANDROID_KEYSTORE_RELEASE_USER | GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD)
			export "$clave=$valor"
			;;
		esac
	done <"$CREDENCIALES"
}

comprobar() {
	command -v "$GODOT" >/dev/null || fallo "no se encuentra Godot ('$GODOT'). Define GODOT=/ruta/a/godot"
	command -v zip >/dev/null || fallo "falta el comando 'zip'"
	[[ -f "$PROYECTO/export_presets.cfg" ]] || fallo "falta lulo-valley/export_presets.cfg"
	comprobar_plantillas
	if [[ -z "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:-}" || -z "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:-}" ||
		-z "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:-}" ]]; then
		cargar_credenciales
	fi
	: "${GODOT_ANDROID_KEYSTORE_RELEASE_PATH:?faltan las credenciales de Android (ver cabecera de este script)}"
	: "${GODOT_ANDROID_KEYSTORE_RELEASE_USER:?faltan las credenciales de Android}"
	: "${GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD:?faltan las credenciales de Android}"
	[[ -f "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" ]] || fallo "no existe el keystore de Android"
}

exportar() {
	local preset="$1" destino="$2"
	echo "==> Exportando $preset"
	mkdir -p "$(dirname "$destino")"
	local salida
	salida="$("$GODOT" --headless --path "$PROYECTO" --export-release "$preset" "$destino" 2>&1)" || {
		echo "$salida"
		fallo "falló la exportación de $preset"
	}
	[[ -f "$destino" ]] || {
		echo "$salida"
		fallo "no se generó $destino"
	}
}

comprobar
rm -rf "$BUILDS"
mkdir -p "$BUILDS"

echo "==> Importando recursos"
salida_import="$("$GODOT" --headless --path "$PROYECTO" --import 2>&1)" || {
	echo "$salida_import"
	fallo "falló la importación"
}

exportar "Web" "$BUILDS/web/index.html"
(cd "$BUILDS/web" && zip -qr ../noches-de-diciembre-web.zip .)

exportar "Windows Desktop" "$BUILDS/windows/Noches de Diciembre.exe"
(cd "$BUILDS/windows" && zip -qr ../noches-de-diciembre-windows.zip .)

exportar "Linux" "$BUILDS/linux/Noches de Diciembre.x86_64"
(cd "$BUILDS/linux" && zip -qr ../noches-de-diciembre-linux.zip .)

exportar "Android" "$BUILDS/noches-de-diciembre-android.apk"

echo "==> Resultado en $BUILDS"
ls -lh "$BUILDS"/*.zip "$BUILDS"/*.apk
echo "OK: versiones listas para descargar"
