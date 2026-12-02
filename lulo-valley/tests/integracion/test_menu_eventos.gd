extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/menu_eventos.tscn")

var _menu: MenuEventos
var _a: DatosEventoFestivo
var _b: DatosEventoFestivo


func before_each() -> void:
	_a = _crear(&"uno", 12, 1)
	_b = _crear(&"dos", 1, 1)
	_menu = ESCENA.instantiate() as MenuEventos
	add_child_autofree(_menu)
	_menu.configurar([_a, _b] as Array[DatosEventoFestivo])


func after_each() -> void:
	get_tree().paused = false


func _crear(id: StringName, mes: int, dia: int) -> DatosEventoFestivo:
	var datos := DatosEventoFestivo.new()
	datos.id = id
	datos.nombre = "Evento %s" % id
	datos.mes = mes
	datos.dia = dia
	datos.nodo_residente = &"X"
	return datos


func _tecla(accion: StringName) -> InputEventAction:
	var evento := InputEventAction.new()
	evento.action = accion
	evento.pressed = true
	return evento


func test_la_accion_menu_eventos_existe_y_es_la_tecla_f9() -> void:
	assert_true(InputMap.has_action(&"menu_eventos"))
	var teclas: Array[int] = []
	for evento: InputEvent in InputMap.action_get_events(&"menu_eventos"):
		var tecla := evento as InputEventKey
		if tecla != null:
			teclas.append(tecla.physical_keycode)
	assert_has(teclas, KEY_F9)


func test_empieza_cerrado_y_sin_pausar() -> void:
	assert_false(_menu.esta_abierto())
	assert_false(_menu.visible)
	assert_false(get_tree().paused)


func test_abrir_lo_muestra_y_pausa_el_juego() -> void:
	_menu.abrir()
	assert_true(_menu.esta_abierto())
	assert_true(_menu.visible)
	assert_true(get_tree().paused)


func test_cerrar_oculta_y_reanuda() -> void:
	_menu.abrir()
	_menu.cerrar()
	assert_false(_menu.esta_abierto())
	assert_false(get_tree().paused)


func test_el_menu_sigue_vivo_con_el_juego_en_pausa() -> void:
	assert_eq(_menu.process_mode, Node.PROCESS_MODE_ALWAYS)


func test_f9_alterna_abrir_y_cerrar() -> void:
	_menu._unhandled_input(_tecla(&"menu_eventos"))
	assert_true(_menu.esta_abierto())
	_menu._unhandled_input(_tecla(&"menu_eventos"))
	assert_false(_menu.esta_abierto())


func test_lista_un_boton_por_evento() -> void:
	_menu.abrir()
	assert_eq(_menu.botones().size(), 2)
	assert_string_contains(_menu.botones()[0].text, "Evento uno")
	assert_string_contains(_menu.botones()[1].text, "Evento dos")


func test_pulsar_un_boton_elige_el_evento_cierra_y_reanuda() -> void:
	watch_signals(_menu)
	_menu.abrir()
	_menu.botones()[1].pressed.emit()
	assert_signal_emitted_with_parameters(_menu, "evento_elegido", [_b])
	assert_false(_menu.esta_abierto())
	assert_false(get_tree().paused)


func test_si_el_juego_ya_estaba_en_pausa_al_cerrar_sigue_pausado() -> void:
	get_tree().paused = true
	_menu.abrir()
	_menu.cerrar()
	assert_true(get_tree().paused)


func test_la_granja_tiene_gestor_y_menu_conectados_con_el_registro() -> void:
	var granja := (load("res://scenes/mundo/granja.tscn") as PackedScene).instantiate()
	add_child_autofree(granja)
	var gestor := granja.get_node("GestorEventos") as GestorEventos
	var menu := granja.get_node("MenuEventos") as MenuEventos
	assert_not_null(gestor)
	assert_not_null(menu)
	menu.abrir()
	assert_eq(menu.botones().size(), RegistroEventos.cargar_todos().size())
	menu.cerrar()


func test_si_el_menu_sale_del_arbol_abierto_devuelve_la_pausa() -> void:
	_menu.abrir()
	remove_child(_menu)
	assert_false(get_tree().paused, "el juego no queda congelado")
	add_child_autofree(_menu)


func test_si_el_menu_sale_del_arbol_abierto_respeta_la_pausa_previa() -> void:
	get_tree().paused = true
	_menu.abrir()
	remove_child(_menu)
	assert_true(get_tree().paused)
	add_child_autofree(_menu)


func test_si_el_menu_sale_del_arbol_cerrado_no_toca_la_pausa() -> void:
	get_tree().paused = true
	remove_child(_menu)
	assert_true(get_tree().paused)
	add_child_autofree(_menu)
