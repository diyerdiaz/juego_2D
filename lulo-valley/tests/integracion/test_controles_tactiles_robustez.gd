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


func test_no_hay_boton_de_pausa_porque_nadie_escucha_pausar() -> void:
	_crear(true)
	assert_null(_controles.boton(&"pausar"))


func test_el_boton_de_eventos_se_llama_eventos() -> void:
	_crear(true)
	assert_eq(_controles.boton(&"menu_eventos").etiqueta, "Eventos")


func test_un_toque_cancelado_suelta_el_boton() -> void:
	_crear(true)
	var centro: Vector2 = _centro(&"interactuar")
	_controles.procesar_evento(_toque(0, centro, true))
	var cancelado := _toque(0, centro, true)
	cancelado.canceled = true
	_controles.procesar_evento(cancelado)
	assert_false(Input.is_action_pressed(&"interactuar"))


func test_perder_el_foco_suelta_joystick_y_botones() -> void:
	for aviso: int in [
		Node.NOTIFICATION_APPLICATION_FOCUS_OUT,
		Node.NOTIFICATION_WM_WINDOW_FOCUS_OUT,
		Node.NOTIFICATION_APPLICATION_PAUSED,
	]:
		_crear(true)
		var base: Vector2 = _centro_joystick()
		_controles.procesar_evento(_toque(0, base, true))
		_controles.procesar_evento(_arrastre(0, base + Vector2(200.0, 0.0)))
		_controles.procesar_evento(_toque(1, _centro(&"interactuar"), true))
		_controles.notification(aviso)
		assert_false(Input.is_action_pressed(&"mover_derecha"), str(aviso))
		assert_false(Input.is_action_pressed(&"interactuar"), str(aviso))
		_controles.procesar_evento(_toque(1, _centro(&"interactuar"), false))
		_controles.queue_free()
		await get_tree().process_frame


func test_tras_perder_el_foco_el_dedo_viejo_ya_no_cuenta() -> void:
	_crear(true)
	var base: Vector2 = _centro_joystick()
	_controles.procesar_evento(_toque(0, base, true))
	_controles.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_controles.procesar_evento(_arrastre(0, base + Vector2(200.0, 0.0)))
	assert_false(Input.is_action_pressed(&"mover_derecha"))


func test_arrastrar_el_dedo_fuera_del_boton_y_soltar_lo_libera() -> void:
	_crear(true)
	var centro: Vector2 = _centro(&"usar_herramienta")
	_controles.procesar_evento(_toque(0, centro, true))
	_controles.procesar_evento(_arrastre(0, centro + Vector2(-400.0, -200.0)))
	_controles.procesar_evento(_toque(0, centro + Vector2(-400.0, -200.0), false))
	assert_false(Input.is_action_pressed(&"usar_herramienta"))


func test_el_joystick_quieto_no_pisa_una_tecla_del_teclado() -> void:
	_crear(true)
	Input.action_press(&"mover_derecha")
	var base: Vector2 = _centro_joystick()
	_controles.procesar_evento(_toque(0, base, true))
	_controles.procesar_evento(_toque(0, base, false))
	assert_true(Input.is_action_pressed(&"mover_derecha"))


func test_la_esquina_del_cuadro_de_un_boton_redondo_no_lo_pulsa() -> void:
	_crear(true)
	var rect: Rect2 = _controles.boton(&"interactuar").get_global_rect()
	_controles.procesar_evento(_toque(0, rect.position + Vector2.ONE * 2.0, true))
	assert_false(Input.is_action_pressed(&"interactuar"))
