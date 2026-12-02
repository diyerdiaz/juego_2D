extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/velitas.tscn")
const FICHA: DatosEventoFestivo = preload("res://datos/eventos/velitas.tres")
const MENSAJE: String = "¡Feliz día de las velitas!"
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
const AREA_DEL_CAMINO: Rect2 = Rect2(0, 0, 192, 128)
const ANOCHECER: int = 18 * 60
const VELOCIDAD_INSTANTANEA: float = 100000.0

var _evento: EventoVelitas


func before_each() -> void:
	EstadoJuego.nueva_partida()
	_evento = ESCENA.instantiate() as EventoVelitas
	_evento.fecha = FECHA
	add_child_autofree(_evento)
	_evento.iniciar()


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _colocar_todas() -> Array[Velita]:
	var colocadas: Array[Velita] = []
	while true:
		var velita: Velita = _evento.colocar_siguiente()
		if velita == null:
			break
		colocadas.append(velita)
	return colocadas


func _globos_con(texto: String) -> int:
	var cuenta: int = 0
	for elfo: Elfo in _evento.elfos:
		var globo: GloboDialogo = elfo.globo_actual()
		if globo != null and globo.texto() == texto:
			cuenta += 1
	return cuenta


func test_la_ficha_es_el_7_de_diciembre_al_anochecer() -> void:
	assert_true(FICHA.es_valido())
	assert_eq(FICHA.id, &"velitas")
	assert_eq(FICHA.mes, 12)
	assert_eq(FICHA.dia, 7)
	assert_eq(FICHA.hora_inicio_juego, ANOCHECER)
	assert_gt(FICHA.duracion_minutos, 0)


func test_la_ficha_esta_en_el_indice_y_en_el_menu() -> void:
	assert_not_null(RegistroEventos.buscar(&"velitas"))
	var ids: Array[StringName] = []
	for datos: DatosEventoFestivo in RegistroEventos.cargar_todos():
		ids.append(datos.id)
	assert_has(ids, &"velitas")


func test_hay_elfos_y_no_hay_polvora() -> void:
	assert_gte(_evento.elfos.size(), 4)
	assert_null(_evento.get_node_or_null("Fuegos"))


func test_al_iniciar_todavia_no_hay_velitas() -> void:
	assert_eq(_evento.velitas.size(), 0)
	assert_false(_evento.esta_completado())


func test_el_temporizador_de_colocacion_usa_el_intervalo_de_los_datos() -> void:
	var reloj := _evento.get_node("TemporizadorVelitas") as Timer
	assert_false(reloj.is_stopped())
	assert_eq(reloj.wait_time, _evento.intervalo_colocacion)


func test_los_puntos_de_las_velitas_caen_dentro_del_camino() -> void:
	assert_gte(_evento.puntos_velitas.size(), 8)
	for punto: Vector2 in _evento.puntos_velitas:
		assert_true(AREA_DEL_CAMINO.has_point(FICHA.posicion + punto), "punto %s" % punto)


func test_colocar_una_velita_la_deja_apagada_en_su_punto() -> void:
	var velita: Velita = _evento.colocar_siguiente()
	assert_not_null(velita)
	assert_false(velita.esta_encendida())
	assert_eq(velita.position, _evento.puntos_velitas[0])
	assert_eq(velita.get_parent(), _evento)


func test_se_colocan_una_por_una_hasta_agotar_los_puntos() -> void:
	var colocadas: Array[Velita] = _colocar_todas()
	assert_eq(colocadas.size(), _evento.puntos_velitas.size())
	assert_null(_evento.colocar_siguiente())
	assert_eq(_evento.velitas.size(), colocadas.size())


func test_el_elfo_asignado_camina_hasta_la_velita_y_la_enciende() -> void:
	_evento.velocidad_elfos = VELOCIDAD_INSTANTANEA
	_evento.pausa_antes_de_encender = 0.0
	var velita: Velita = _evento.colocar_siguiente()
	await wait_until(func() -> bool: return velita.esta_encendida(), 2.0)
	assert_true(velita.esta_encendida())
	var elfo: Elfo = _evento.elfos[0]
	assert_lt(elfo.position.distance_to(velita.position), 40.0, "el elfo quedó junto a la velita")


func test_el_elfo_tarda_en_llegar_y_deja_tiempo_al_jugador() -> void:
	var velita: Velita = _evento.colocar_siguiente()
	await wait_physics_frames(2)
	assert_false(velita.esta_encendida(), "al colocarla sigue apagada")


func test_el_jugador_puede_encenderla_antes_que_el_elfo() -> void:
	_evento.velocidad_elfos = VELOCIDAD_INSTANTANEA
	_evento.pausa_antes_de_encender = 0.3
	var velita: Velita = _evento.colocar_siguiente()
	watch_signals(velita)
	assert_true(velita.interactuar())
	await wait_seconds(0.6)
	assert_signal_emit_count(velita, "encendida", 1)


func test_no_se_completa_mientras_falten_velitas_por_colocar() -> void:
	for _vuelta in 3:
		_evento.colocar_siguiente().encender()
	assert_false(_evento.esta_completado())
	assert_eq(_globos_con(MENSAJE), 0)


func test_no_se_completa_mientras_haya_velitas_apagadas() -> void:
	var colocadas: Array[Velita] = _colocar_todas()
	for indice in colocadas.size() - 1:
		colocadas[indice].encender()
	assert_false(_evento.esta_completado())


func test_al_encender_la_ultima_aparece_el_mensaje_y_los_elfos_celebran() -> void:
	watch_signals(_evento)
	for velita: Velita in _colocar_todas():
		velita.encender()
	assert_true(_evento.esta_completado())
	assert_signal_emit_count(_evento, "velitas_completadas", 1)
	assert_eq(_globos_con(MENSAJE), 1, "un elfo dice el mensaje festivo")
	for elfo: Elfo in _evento.elfos:
		assert_eq(elfo.animacion(), &"aplaudir")


func test_la_celebracion_ocurre_una_sola_vez_aunque_se_sigan_encendiendo() -> void:
	watch_signals(_evento)
	var colocadas: Array[Velita] = _colocar_todas()
	for velita: Velita in colocadas:
		velita.encender()
	colocadas[0].encender()
	_evento.colocar_siguiente()
	assert_signal_emit_count(_evento, "velitas_completadas", 1)


func test_al_completarse_se_detienen_las_frases_y_la_colocacion() -> void:
	for velita: Velita in _colocar_todas():
		velita.encender()
	assert_true((_evento.get_node("TemporizadorVelitas") as Timer).is_stopped())
	assert_true((_evento.get_node("TemporizadorFrases") as Timer).is_stopped())


func test_mientras_trabajan_los_elfos_dicen_las_frases_de_los_datos() -> void:
	var globo: GloboDialogo = _evento.decir_siguiente()
	assert_has(_evento.celebracion.frases, globo.texto())


func test_acelerar_reduce_los_tiempos_de_colocacion_y_de_caminata() -> void:
	var intervalo: float = _evento.intervalo_colocacion
	var velocidad: float = _evento.velocidad_elfos
	var pausa: float = _evento.pausa_antes_de_encender
	_evento.acelerar(2.0)
	assert_eq(_evento.intervalo_colocacion, intervalo / 2.0)
	assert_eq(_evento.velocidad_elfos, velocidad * 2.0)
	assert_eq(_evento.pausa_antes_de_encender, pausa / 2.0)
	var reloj := _evento.get_node("TemporizadorVelitas") as Timer
	assert_eq(reloj.wait_time, _evento.intervalo_colocacion)


func test_el_gestor_las_lanza_el_7_de_diciembre_al_anochecer_y_no_antes() -> void:
	var contenedor := Node2D.new()
	add_child_autofree(contenedor)
	var gestor := GestorEventos.new()
	gestor.eventos = [FICHA] as Array[DatosEventoFestivo]
	contenedor.add_child(gestor)
	TemporadaNavidad.fecha_forzada = FECHA
	EstadoJuego.calendario.adelantar_a(ANOCHECER - 1)
	gestor.evaluar()
	assert_false(gestor.esta_activo(&"velitas"))
	EstadoJuego.calendario.adelantar_a(ANOCHECER)
	gestor.evaluar()
	assert_true(gestor.esta_activo(&"velitas"))
	var evento := contenedor.get_node_or_null("Velitas") as EventoVelitas
	assert_not_null(evento)
	assert_eq(evento.position, FICHA.posicion)


func test_al_terminar_el_evento_se_desvanece_y_avisa() -> void:
	watch_signals(_evento)
	_evento.finalizar()
	assert_true(_evento.esta_terminando())
	assert_true((_evento.get_node("TemporizadorVelitas") as Timer).is_stopped())
	await wait_for_signal(_evento.evento_terminado, 3.0)
	assert_signal_emitted(_evento, "evento_terminado")
	assert_lte(_evento.modulate.a, 0.01)
