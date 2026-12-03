extends GutTest

const RUTA: String = "res://export_presets.cfg"
const PRESETS: Array[String] = ["Web", "Windows Desktop", "Linux", "Android"]
const EXCLUIDOS: Array[String] = [
	"tests/*",
	"addons/gut/*",
	"scenes/demo/*",
	"scripts/presentacion/demo/*",
	"docs/*",
	"PROJECT_CONTEXT.md",
]


func _texto() -> String:
	return FileAccess.get_file_as_string(RUTA)


func _cargar() -> ConfigFile:
	var cfg := ConfigFile.new()
	assert_eq(cfg.load(RUTA), OK, "export_presets.cfg debe poder leerse")
	return cfg


func _secciones_preset(cfg: ConfigFile) -> Array[String]:
	var secciones: Array[String] = []
	for seccion: String in cfg.get_sections():
		if seccion.begins_with("preset.") and not seccion.ends_with(".options"):
			secciones.append(seccion)
	return secciones


func _opcion(cfg: ConfigFile, seccion: String, clave: String) -> String:
	return str(cfg.get_value(seccion, clave, ""))


func _nombres() -> Array[String]:
	var cfg := _cargar()
	var nombres: Array[String] = []
	for seccion: String in _secciones_preset(cfg):
		nombres.append(str(cfg.get_value(seccion, "name", "")))
	return nombres


func test_el_archivo_de_presets_existe() -> void:
	assert_true(FileAccess.file_exists(RUTA))


func test_estan_los_cuatro_presets() -> void:
	var nombres := _nombres()
	for preset: String in PRESETS:
		assert_has(nombres, preset)


func test_no_guarda_contrasenas_ni_rutas_personales() -> void:
	var texto := _texto().to_lower()
	assert_false(texto.contains("password"), "no debe tener contraseñas")
	assert_false(texto.contains("/home/"), "no debe tener rutas personales")


func test_no_hay_claves_de_keystore_ni_de_contrasena() -> void:
	var cfg := _cargar()
	for seccion: String in cfg.get_sections():
		for clave: String in cfg.get_section_keys(seccion):
			var minuscula := clave.to_lower()
			assert_false(minuscula.begins_with("keystore/"), "%s/%s" % [seccion, clave])
			assert_false(minuscula.contains("password"), "%s/%s" % [seccion, clave])


func test_cada_preset_excluye_pruebas_demos_y_documentacion() -> void:
	var cfg := _cargar()
	for seccion: String in _secciones_preset(cfg):
		var filtro := str(cfg.get_value(seccion, "exclude_filter", ""))
		var patrones: PackedStringArray = filtro.split(",", false)
		for i: int in patrones.size():
			patrones[i] = patrones[i].strip_edges()
		for esperado: String in EXCLUIDOS:
			assert_has(patrones, esperado, "%s debe excluir %s" % [seccion, esperado])


func test_la_web_no_usa_hilos() -> void:
	assert_true(_texto().contains("variant/thread_support=false"))


func test_android_es_horizontal_arm64_firmado_y_tiene_el_paquete() -> void:
	var cfg := _cargar()
	var opciones := ""
	for seccion: String in _secciones_preset(cfg):
		if str(cfg.get_value(seccion, "name", "")) == "Android":
			opciones = seccion + ".options"
	assert_ne(opciones, "", "falta el preset Android")
	assert_eq(_opcion(cfg, opciones, "package/unique_name"), "com.nochesdediciembre.juego")
	assert_eq(_opcion(cfg, opciones, "screen/orientation"), "0")
	assert_eq(_opcion(cfg, opciones, "package/signed"), "true")
	assert_eq(_opcion(cfg, opciones, "architectures/arm64-v8a"), "true")
	for otra: String in ["armeabi-v7a", "x86", "x86_64"]:
		assert_eq(_opcion(cfg, opciones, "architectures/" + otra), "false", otra)


func test_el_nombre_visible_de_los_presets_es_noches_de_diciembre() -> void:
	var cfg := _cargar()
	var opciones := ""
	for seccion: String in _secciones_preset(cfg):
		if str(cfg.get_value(seccion, "name", "")) == "Android":
			opciones = seccion + ".options"
	assert_eq(_opcion(cfg, opciones, "package/name"), "Noches de Diciembre")
	var texto := _texto().to_lower()
	assert_false(texto.contains("lulo valley"), "no debe quedar el nombre antiguo")
	assert_false(texto.contains("lulovalley"), "ni en los archivos exportados")
	assert_true(_texto().contains('application/product_name="Noches de Diciembre"'))
