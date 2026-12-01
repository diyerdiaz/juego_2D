extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/transicion_dormir.tscn")

var _transicion: TransicionDormir


func before_each() -> void:
	EstadoJuego.nueva_partida()
	_transicion = ESCENA.instantiate() as TransicionDormir
	_transicion.duracion_fundido = 0.05
	_transicion.duracion_texto = 0.05
	add_child_autofree(_transicion)


func after_each() -> void:
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _fondo() -> ColorRect:
	return _transicion.get_node("%Fondo") as ColorRect


func test_empieza_invisible_y_no_se_detiene_con_la_pausa() -> void:
	assert_eq(_fondo().modulate.a, 0.0)
	assert_eq(_transicion.process_mode, Node.PROCESS_MODE_ALWAYS)


func test_la_duracion_total_por_defecto_ronda_1_5_segundos() -> void:
	var original := ESCENA.instantiate() as TransicionDormir
	var total: float = original.duracion_fundido * 2.0 + original.duracion_texto
	assert_almost_eq(total, 1.5, 0.3)
	original.free()


func test_dormir_solicitado_pasa_al_dia_siguiente_con_fundido() -> void:
	watch_signals(_transicion)
	BusEventos.dormir_solicitado.emit()
	assert_true(get_tree().paused, "el mundo se detiene durante la transición")
	await wait_for_signal(_transicion.transicion_terminada, 3.0)
	assert_eq(EstadoJuego.calendario.dia, 2)
	assert_false(get_tree().paused)
	assert_eq(_fondo().modulate.a, 0.0)


func test_muestra_el_texto_del_nuevo_dia() -> void:
	BusEventos.dormir_solicitado.emit()
	await wait_for_signal(_transicion.transicion_terminada, 3.0)
	assert_eq((_transicion.get_node("%Texto") as Label).text, "Día 2")


func test_el_dia_cambia_cuando_la_pantalla_esta_en_negro() -> void:
	var alfa_al_cambiar: Array[float] = []
	BusEventos.dia_cambiado.connect(func() -> void: alfa_al_cambiar.append(_fondo().modulate.a))
	BusEventos.dormir_solicitado.emit()
	await wait_for_signal(_transicion.transicion_terminada, 3.0)
	assert_eq(alfa_al_cambiar, [1.0] as Array[float])


func test_ignora_una_segunda_peticion_mientras_transcurre() -> void:
	BusEventos.dormir_solicitado.emit()
	BusEventos.dormir_solicitado.emit()
	await wait_for_signal(_transicion.transicion_terminada, 3.0)
	assert_eq(EstadoJuego.calendario.dia, 2)


func test_se_puede_dormir_otra_vez_despues() -> void:
	for i in 2:
		BusEventos.dormir_solicitado.emit()
		await wait_for_signal(_transicion.transicion_terminada, 3.0)
	assert_eq(EstadoJuego.calendario.dia, 3)


func test_dormir_pedido_durante_otra_transicion_se_ejecuta_al_terminar() -> void:
	_transicion.ejecutar(func() -> void: pass, false)
	BusEventos.dormir_solicitado.emit()
	await wait_for_signal(_transicion.transicion_terminada, 3.0)
	assert_eq(EstadoJuego.calendario.dia, 1, "aún no durmió: era otra transición")
	await wait_for_signal(_transicion.transicion_terminada, 3.0)
	assert_eq(EstadoJuego.calendario.dia, 2, "el sueño pendiente no se pierde")


func test_al_salir_del_arbol_en_plena_transicion_se_quita_la_pausa() -> void:
	var otra := ESCENA.instantiate() as TransicionDormir
	add_child(otra)
	otra.ejecutar(func() -> void: pass, false)
	assert_true(get_tree().paused)
	remove_child(otra)
	assert_false(get_tree().paused)
	otra.free()
