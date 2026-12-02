extends GutTest

const F11: int = 4194342


func test_el_proyecto_arranca_en_pantalla_completa() -> void:
	assert_eq(_entero("display/window/size/mode"), DisplayServer.WINDOW_MODE_FULLSCREEN)


func test_el_escalado_es_fraccional_y_mantiene_la_proporcion() -> void:
	assert_eq(_texto("display/window/stretch/scale_mode"), "fractional")
	assert_eq(_texto("display/window/stretch/aspect"), "keep")
	assert_eq(_texto("display/window/stretch/mode"), "canvas_items")


func test_la_resolucion_base_se_mantiene() -> void:
	assert_eq(_entero("display/window/size/viewport_width"), 960)
	assert_eq(_entero("display/window/size/viewport_height"), 540)


func test_modo_siguiente_de_pantalla_completa_es_ventana() -> void:
	assert_eq(
		GestorPantalla.modo_siguiente(DisplayServer.WINDOW_MODE_FULLSCREEN),
		DisplayServer.WINDOW_MODE_WINDOWED
	)


func test_modo_siguiente_de_ventana_es_pantalla_completa() -> void:
	assert_eq(
		GestorPantalla.modo_siguiente(DisplayServer.WINDOW_MODE_WINDOWED),
		DisplayServer.WINDOW_MODE_FULLSCREEN
	)


func test_modo_siguiente_de_maximizada_es_pantalla_completa() -> void:
	assert_eq(
		GestorPantalla.modo_siguiente(DisplayServer.WINDOW_MODE_MAXIMIZED),
		DisplayServer.WINDOW_MODE_FULLSCREEN
	)


func test_la_accion_alternar_pantalla_completa_usa_f11() -> void:
	assert_true(InputMap.has_action("alternar_pantalla_completa"))
	var teclas: Array[int] = []
	for evento in InputMap.action_get_events("alternar_pantalla_completa"):
		var tecla: InputEventKey = evento as InputEventKey
		teclas.append(tecla.physical_keycode)
	assert_eq(teclas, [F11])


func test_el_hud_anuncia_f11() -> void:
	assert_true(Hud.AYUDA.contains("F11"))


func _texto(nombre: String) -> String:
	return str(ProjectSettings.get_setting(nombre))


func _entero(nombre: String) -> int:
	return str(ProjectSettings.get_setting(nombre)).to_int()
