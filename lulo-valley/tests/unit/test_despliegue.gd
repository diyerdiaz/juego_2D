extends GutTest

const RELEASES: String = "https://github.com/diyerdiaz/juego_2D/releases/latest/download/"
const DESCARGAS: Array[String] = [
	"noches-de-diciembre-android.apk",
	"noches-de-diciembre-windows.zip",
	"noches-de-diciembre-linux.zip",
]


func _leer(ruta: String) -> String:
	var raiz := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	return FileAccess.get_file_as_string(raiz.path_join(ruta))


func test_la_pagina_descarga_desde_el_release_de_github() -> void:
	var pagina := _leer("pagina/index.html")
	for archivo: String in DESCARGAS:
		assert_true(pagina.contains(RELEASES + archivo), archivo)
	assert_false(pagina.contains('"descargas/'), "no debe enlazar descargas locales")


func test_el_dockerfile_no_depende_de_builds_que_no_estan_en_git() -> void:
	var dockerfile := _leer("Dockerfile")
	assert_false(dockerfile.contains("builds/"))
	assert_true(dockerfile.contains(RELEASES.trim_suffix("/")))
	assert_true(dockerfile.contains("noches-de-diciembre-web.zip"))
	assert_false(_leer(".dockerignore").contains("builds/"))


func test_compose_sirve_en_plataformas_de_despliegue() -> void:
	var compose := _leer("compose.yaml")
	assert_false(compose.contains("container_name"), "choca entre despliegues")
	assert_true(compose.contains("8056:8056"), "puerto pedido por el usuario")
	assert_true(_leer("docker/nginx.conf").contains("listen 8056;"))
	assert_true(_leer("Dockerfile").contains("EXPOSE 8056"))
