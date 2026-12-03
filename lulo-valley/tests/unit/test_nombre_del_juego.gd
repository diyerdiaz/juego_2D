extends GutTest

const NOMBRE: String = "Noches de Diciembre"
const ANTIGUOS: Array[String] = [
	"lulo valley",
	"lulovalley",
	"lulo-valley-web",
	"lulo-valley-windows",
	"lulo-valley-linux",
	"lulo-valley-android",
]
const ARCHIVOS_PUBLICOS: Array[String] = [
	"pagina/index.html",
	"Dockerfile",
	".dockerignore",
	"compose.yaml",
	"scripts_dev/exportar.sh",
	"scripts_dev/ver_pagina.sh",
]


func _raiz() -> String:
	return ProjectSettings.globalize_path("res://").path_join("..").simplify_path()


func test_el_proyecto_se_llama_noches_de_diciembre() -> void:
	assert_eq(str(ProjectSettings.get_setting("application/config/name")), NOMBRE)


func test_los_archivos_publicos_no_usan_el_nombre_antiguo() -> void:
	for ruta: String in ARCHIVOS_PUBLICOS:
		var texto := FileAccess.get_file_as_string(_raiz().path_join(ruta)).to_lower()
		assert_ne(texto, "", "%s debe existir" % ruta)
		for antiguo: String in ANTIGUOS:
			assert_false(texto.contains(antiguo), "%s aún dice %s" % [ruta, antiguo])


func test_la_pagina_usa_el_nombre_nuevo_y_las_descargas_nuevas() -> void:
	var texto := FileAccess.get_file_as_string(_raiz().path_join("pagina/index.html"))
	assert_true(texto.contains("<title>%s" % NOMBRE.to_upper()))
	assert_true(texto.contains("NOCHES DE<br>DICIEMBRE"))
	for archivo: String in [
		"noches-de-diciembre-android.apk",
		"noches-de-diciembre-windows.zip",
		"noches-de-diciembre-linux.zip",
	]:
		assert_true(texto.contains("descargas/" + archivo), archivo)
