extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/transicion_dormir.tscn")
const ESCENA_GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")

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


func test_el_jugador_no_se_mueve_durante_la_transicion() -> void:
	var granja := ESCENA_GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.control_manual = false
	var inicio: Vector2 = jugador.position
	var granja_transicion := granja.get_node("TransicionDormir") as TransicionDormir
	granja_transicion.duracion_fundido = 0.1
	granja_transicion.duracion_texto = 0.1
	BusEventos.dormir_solicitado.emit()
	jugador.entrada_externa = Vector2.RIGHT
	await wait_physics_frames(5)
	assert_eq(jugador.position, inicio)
	await wait_for_signal(granja_transicion.transicion_terminada, 3.0)
	assert_eq(EstadoJuego.calendario.dia, 2)
