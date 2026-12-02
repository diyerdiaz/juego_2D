extends GutTest
## Final del reto de las velitas: completarse, celebrar y terminar con normalidad.

const ESCENA: PackedScene = preload("res://scenes/eventos/velitas.tscn")
const MENSAJE: String = "¡Feliz día de las velitas!"
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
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
