extends GutTest
## El reto del Día de las velitas: buscar las velitas, llevarlas a los elfos y verlas prender.

const ESCENA: PackedScene = preload("res://scenes/eventos/velitas.tscn")
const FICHA: DatosEventoFestivo = preload("res://datos/eventos/velitas.tres")
const MENSAJE: String = "¡Feliz día de las velitas!"
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
const AREA_DEL_CAMINO: Rect2 = Rect2(0, 0, 192, 128)
const CAPA_INTERACTUABLES: int = 4
const VELOCIDAD_INSTANTANEA: float = 100000.0
const ESPERA_ELFOS: float = 3.0

var _evento: EventoVelitas


func before_each() -> void:
	EstadoJuego.nueva_partida()
	_evento = ESCENA.instantiate() as EventoVelitas
	_evento.fecha = FECHA
	_evento.velocidad_elfos = VELOCIDAD_INSTANTANEA
	_evento.pausa_antes_de_encender = 0.0
	_evento.pausa_tras_celebrar = 0.2
	add_child_autofree(_evento)
	_evento.iniciar()


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _recoger(cantidad: int) -> void:
	for _vuelta in cantidad:
		_evento.perdidas[0].interactuar()


func _completar() -> void:
	_recoger(_evento.puntos_velitas.size())
	_evento.entregar()
	await wait_until(_evento.esta_completado, ESPERA_ELFOS)


func _globos_con(texto: String) -> int:
	var cuenta: int = 0
	for elfo: Elfo in _evento.elfos:
		var globo: GloboDialogo = elfo.globo_actual()
		if globo != null and globo.texto() == texto:
			cuenta += 1
	return cuenta


func test_hay_elfos_y_no_hay_polvora() -> void:
	assert_gte(_evento.elfos.size(), 4)
	assert_null(_evento.get_node_or_null("Fuegos"))


func test_al_iniciar_no_hay_velitas_en_el_camino_y_hay_diez_escondidas() -> void:
	assert_eq(_evento.velitas.size(), 0)
	assert_eq(_evento.perdidas.size(), 10)
	assert_eq(_evento.busqueda.total(), _evento.puntos_velitas.size())
	assert_false(_evento.esta_completado())


func test_las_velitas_escondidas_estan_en_sus_puntos_y_son_hijas_del_evento() -> void:
	for indice in _evento.perdidas.size():
		var perdida: VelitaPerdida = _evento.perdidas[indice]
		assert_eq(perdida.position, _evento.puntos_escondite[indice])
		assert_eq(perdida.get_parent(), _evento)
		assert_true(perdida.is_in_group(&"interactuables"))


func test_ya_no_hay_colocacion_automatica_por_temporizador() -> void:
	assert_null(_evento.get_node_or_null("TemporizadorVelitas"))
	await wait_seconds(0.5)
	assert_eq(_evento.velitas.size(), 0)


func test_al_empezar_un_elfo_avisa_que_se_perdieron_las_velitas() -> void:
	assert_eq(_globos_con(_evento.mensaje_inicio), 1)
	assert_true(_evento.marcador_visible())
	assert_eq(_evento.texto_contador(), "Velitas: 0 / 10")


func test_los_puntos_del_camino_siguen_dentro_del_camino() -> void:
	assert_gte(_evento.puntos_velitas.size(), 8)
	for punto: Vector2 in _evento.puntos_velitas:
		assert_true(AREA_DEL_CAMINO.has_point(FICHA.posicion + punto), "punto %s" % punto)


func test_recoger_una_velita_la_lleva_el_jugador_y_actualiza_el_aviso() -> void:
	_recoger(2)
	assert_eq(_evento.busqueda.en_mano(), 2)
	assert_eq(_evento.busqueda.entregadas(), 0)
	assert_eq(_evento.perdidas.size(), 8)
	assert_string_contains(_evento.texto_contador(), "0 / 10")
	assert_string_contains(_evento.texto_contador(), "2")


func test_recoger_no_coloca_nada_en_el_camino() -> void:
	_recoger(3)
	await wait_seconds(0.3)
	assert_eq(_evento.velitas.size(), 0)


func test_llegar_sin_velitas_el_elfo_lo_dice_y_no_pasa_nada() -> void:
	assert_eq(_evento.entregar(), 0)
	assert_eq(_globos_con(_evento.mensaje_sin_velitas), 1)
	assert_eq(_evento.velitas.size(), 0)


func test_entregar_coloca_una_velita_apagada_en_el_camino_por_cada_entregada() -> void:
	_recoger(2)
	assert_eq(_evento.entregar(), 2)
	assert_eq(_evento.velitas.size(), 2)
	assert_eq(_evento.velitas[0].position, _evento.puntos_velitas[0])
	assert_eq(_evento.velitas[1].position, _evento.puntos_velitas[1])
	assert_eq(_evento.velitas[0].get_parent(), _evento)
	assert_eq(_evento.busqueda.entregadas(), 2)
	assert_eq(_evento.busqueda.en_mano(), 0)


func test_la_entrega_es_incremental() -> void:
	_recoger(1)
	_evento.entregar()
	_recoger(2)
	_evento.entregar()
	assert_eq(_evento.velitas.size(), 3)
	assert_eq(_evento.velitas[2].position, _evento.puntos_velitas[2])
	assert_string_contains(_evento.texto_contador(), "3 / 10")


func test_las_velitas_del_camino_no_son_interactuables_para_que_E_entregue() -> void:
	_recoger(3)
	_evento.entregar()
	for velita: Velita in _evento.velitas:
		assert_false(velita.is_in_group(&"interactuables"))


func test_el_elfo_asignado_camina_hasta_la_velita_y_la_enciende() -> void:
	_recoger(1)
	_evento.entregar()
	var velita: Velita = _evento.velitas[0]
	await wait_until(velita.esta_encendida, ESPERA_ELFOS)
	assert_true(velita.esta_encendida(), "la prende un elfo, no el jugador")


func test_la_zona_de_entrega_es_interactuable_y_entrega_al_pulsar_E() -> void:
	var zona := _evento.get_node("ZonaEntrega") as ZonaEntregaVelitas
	assert_true(zona.is_in_group(&"interactuables"))
	assert_eq(zona.collision_layer, CAPA_INTERACTUABLES)
	_recoger(2)
	assert_true(zona.interactuar())
	assert_eq(_evento.velitas.size(), 2)


func test_no_se_completa_con_todas_encontradas_pero_sin_entregar() -> void:
	_recoger(_evento.puntos_velitas.size())
	assert_false(_evento.esta_completado())
	assert_eq(_globos_con(MENSAJE), 0)


func test_no_se_completa_mientras_falten_velitas_por_entregar() -> void:
	_recoger(3)
	_evento.entregar()
	await wait_seconds(0.5)
	assert_false(_evento.esta_completado())


func test_al_entregar_y_encenderse_la_ultima_hay_mensaje_y_los_elfos_celebran() -> void:
	watch_signals(_evento)
	await _completar()
	assert_true(_evento.esta_completado())
	assert_true(_evento.velitas.all(func(v: Velita) -> bool: return v.esta_encendida()))
	assert_signal_emit_count(_evento, "velitas_completadas", 1)
	assert_eq(_globos_con(MENSAJE), 1, "un elfo dice el mensaje festivo")
	for elfo: Elfo in _evento.elfos:
		assert_eq(elfo.animacion(), &"aplaudir")


func test_la_celebracion_ocurre_una_sola_vez() -> void:
	watch_signals(_evento)
	await _completar()
	_evento.entregar()
	assert_signal_emit_count(_evento, "velitas_completadas", 1)


func test_al_completarse_se_detienen_las_frases() -> void:
	await _completar()
	assert_true((_evento.get_node("TemporizadorFrases") as Timer).is_stopped())


func test_tras_celebrar_el_evento_termina_con_normalidad() -> void:
	watch_signals(_evento)
	await _completar()
	await wait_for_signal(_evento.evento_terminado, 3.0)
	assert_signal_emitted(_evento, "evento_terminado")
	assert_true(_evento.esta_terminando())


func test_las_frases_de_los_elfos_siguen_siendo_las_de_los_datos() -> void:
	var globo: GloboDialogo = _evento.decir_siguiente()
	assert_has(_evento.celebracion.frases, globo.texto())


func test_acelerar_reduce_la_caminata_y_la_pausa() -> void:
	var velocidad: float = _evento.velocidad_elfos
	_evento.pausa_antes_de_encender = 1.0
	_evento.acelerar(2.0)
	assert_eq(_evento.velocidad_elfos, velocidad * 2.0)
	assert_eq(_evento.pausa_antes_de_encender, 0.5)


func test_al_terminar_se_desvanece_se_oculta_el_marcador_y_se_retiran_las_escondidas() -> void:
	_recoger(1)
	watch_signals(_evento)
	_evento.finalizar()
	assert_true(_evento.esta_terminando())
	assert_false(_evento.marcador_visible())
	await wait_physics_frames(2)
	assert_eq(_evento.perdidas.size(), 0)
	await wait_for_signal(_evento.evento_terminado, 3.0)
	assert_signal_emitted(_evento, "evento_terminado")
	assert_lte(_evento.modulate.a, 0.01)
