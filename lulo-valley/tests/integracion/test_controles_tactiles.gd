extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/controles_tactiles.tscn")
const ACCIONES_BOTONES: Array[StringName] = [
	&"interactuar",
	&"usar_herramienta",
	&"herramienta_siguiente",
	&"abrir_inventario",
	&"menu_eventos",
]
const ACCIONES_MOVER: Array[StringName] = [
	&"mover_arriba",
	&"mover_abajo",
	&"mover_izquierda",
	&"mover_derecha",
]
const TAMANO_MINIMO: float = 64.0
const ALTO_DEL_HUD: float = 64.0
const CAPA_DEL_MENU: int = 90

var _controles: ControlesTactiles


func after_each() -> void:
	get_tree().paused = false
	for accion: StringName in ACCIONES_BOTONES + ACCIONES_MOVER:
		Input.action_release(accion)


func _crear(es_tactil: bool) -> ControlesTactiles:
	_controles = ESCENA.instantiate() as ControlesTactiles
	_controles.configurar(func() -> bool: return es_tactil)
	add_child_autofree(_controles)
	return _controles


func _toque(indice: int, posicion: Vector2, pulsado: bool) -> InputEventScreenTouch:
	var evento := InputEventScreenTouch.new()
	evento.index = indice
	evento.position = posicion
	evento.pressed = pulsado
	return evento


func _arrastre(indice: int, posicion: Vector2) -> InputEventScreenDrag:
	var evento := InputEventScreenDrag.new()
	evento.index = indice
	evento.position = posicion
	return evento


func _centro(accion: StringName) -> Vector2:
	return _controles.boton(accion).get_global_rect().get_center()


func _centro_joystick() -> Vector2:
	return _controles.joystick().get_global_rect().get_center()


func test_se_muestra_si_hay_pantalla_tactil() -> void:
	_crear(true)
	assert_true(_controles.visible)


func test_se_oculta_si_no_hay_pantalla_tactil() -> void:
	_crear(false)
	assert_false(_controles.visible)


func test_oculto_ignora_los_toques() -> void:
	_crear(false)
	_controles.procesar_evento(_toque(0, _centro(&"interactuar"), true))
	assert_false(Input.is_action_pressed(&"interactuar"))


func test_la_deteccion_real_devuelve_un_booleano_sin_romper() -> void:
	assert_typeof(DeteccionTactil.hay_pantalla_tactil(), TYPE_BOOL)


func test_hay_un_boton_por_cada_accion() -> void:
	_crear(true)
	for accion: StringName in ACCIONES_BOTONES:
		assert_not_null(_controles.boton(accion), String(accion))


func test_los_botones_son_grandes() -> void:
	_crear(true)
	for accion: StringName in ACCIONES_BOTONES:
		var tamano: Vector2 = _controles.boton(accion).size
		assert_gte(tamano.x, TAMANO_MINIMO, String(accion))
		assert_gte(tamano.y, TAMANO_MINIMO, String(accion))


func test_pulsar_y_soltar_un_boton() -> void:
	_crear(true)
	var centro: Vector2 = _centro(&"interactuar")
	_controles.procesar_evento(_toque(0, centro, true))
	assert_true(Input.is_action_pressed(&"interactuar"))
	_controles.procesar_evento(_toque(0, centro, false))
	assert_false(Input.is_action_pressed(&"interactuar"))


func test_cada_boton_dispara_su_accion() -> void:
	_crear(true)
	for accion: StringName in ACCIONES_BOTONES:
		var centro: Vector2 = _centro(accion)
		_controles.procesar_evento(_toque(0, centro, true))
		assert_true(Input.is_action_pressed(accion), String(accion))
		_controles.procesar_evento(_toque(0, centro, false))
		assert_false(Input.is_action_pressed(accion), String(accion))


func test_el_evento_llega_a_los_nodos_que_escuchan_la_accion() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	_crear(true)
	var escucha := EscuchaAccion.new()
	escucha.accion = &"interactuar"
	add_child_autofree(escucha)
	_controles.procesar_evento(_toque(0, _centro(&"interactuar"), true))
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(escucha.recibidas, 1)


func test_el_evento_llega_con_el_arbol_en_pausa() -> void:
	_crear(true)
	var escucha := EscuchaAccion.new()
	escucha.accion = &"menu_eventos"
	escucha.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child_autofree(escucha)
	get_tree().paused = true
	_controles.procesar_evento(_toque(0, _centro(&"menu_eventos"), true))
	await get_tree().process_frame
	await get_tree().process_frame
	assert_eq(escucha.recibidas, 1)


func test_multitactil_mover_y_pulsar_a_la_vez() -> void:
	_crear(true)
	var base: Vector2 = _centro_joystick()
	_controles.procesar_evento(_toque(0, base, true))
	_controles.procesar_evento(_arrastre(0, base + Vector2(200.0, 0.0)))
	_controles.procesar_evento(_toque(1, _centro(&"interactuar"), true))
	assert_true(Input.is_action_pressed(&"mover_derecha"))
	assert_true(Input.is_action_pressed(&"interactuar"))
	_controles.procesar_evento(_toque(1, _centro(&"interactuar"), false))
	assert_false(Input.is_action_pressed(&"interactuar"))
	assert_true(Input.is_action_pressed(&"mover_derecha"))


func test_joystick_analogico_y_soltar_libera_las_cuatro_direcciones() -> void:
	_crear(true)
	var base: Vector2 = _centro_joystick()
	_controles.procesar_evento(_toque(0, base, true))
	_controles.procesar_evento(_arrastre(0, base + Vector2(-10.0, -200.0)))
	assert_true(Input.is_action_pressed(&"mover_arriba"))
	assert_gt(Input.get_action_strength(&"mover_arriba"), 0.9)
	assert_lt(Input.get_action_strength(&"mover_izquierda"), 0.2)
	_controles.procesar_evento(_toque(0, base, false))
	for accion: StringName in ACCIONES_MOVER:
		assert_false(Input.is_action_pressed(accion), String(accion))


func test_joystick_en_zona_muerta_no_mueve() -> void:
	_crear(true)
	var base: Vector2 = _centro_joystick()
	_controles.procesar_evento(_toque(0, base, true))
	_controles.procesar_evento(_arrastre(0, base + Vector2(2.0, 0.0)))
	assert_false(Input.is_action_pressed(&"mover_derecha"))


func test_funciona_con_el_arbol_en_pausa() -> void:
	_crear(true)
	get_tree().paused = true
	assert_eq(_controles.process_mode, Node.PROCESS_MODE_ALWAYS)
	var centro: Vector2 = _centro(&"abrir_inventario")
	_controles.procesar_evento(_toque(0, centro, true))
	assert_true(Input.is_action_pressed(&"abrir_inventario"))
	_controles.procesar_evento(_toque(0, centro, false))
	assert_false(Input.is_action_pressed(&"abrir_inventario"))


func test_al_salir_del_arbol_se_liberan_las_acciones() -> void:
	_crear(true)
	_controles.procesar_evento(_toque(0, _centro(&"usar_herramienta"), true))
	assert_true(Input.is_action_pressed(&"usar_herramienta"))
	_controles.queue_free()
	await get_tree().process_frame
	assert_false(Input.is_action_pressed(&"usar_herramienta"))


func test_un_toque_fuera_de_los_controles_no_dispara_nada() -> void:
	_crear(true)
	_controles.procesar_evento(_toque(0, Vector2(480.0, 270.0), true))
	for accion: StringName in ACCIONES_BOTONES + ACCIONES_MOVER:
		assert_false(Input.is_action_pressed(accion), String(accion))


func test_el_boton_de_eventos_no_tapa_la_barra_del_hud() -> void:
	_crear(true)
	assert_gte(_controles.boton(&"menu_eventos").get_global_rect().position.y, ALTO_DEL_HUD)


func test_va_por_encima_del_menu_de_eventos() -> void:
	_crear(true)
	assert_gt(_controles.layer, CAPA_DEL_MENU)


func test_en_la_granja_existe_y_en_pc_esta_oculto() -> void:
	var granja: Node = (load("res://scenes/mundo/granja.tscn") as PackedScene).instantiate()
	add_child_autofree(granja)
	var controles := granja.find_children("*", "ControlesTactiles", true, false)
	assert_eq(controles.size(), 1)
	assert_false((controles[0] as ControlesTactiles).visible)
