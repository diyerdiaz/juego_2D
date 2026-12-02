extends GutTest
## La zona de entrega junto a los elfos: E entrega, avisa o no hace nada.

const ESCENA: PackedScene = preload("res://scenes/eventos/velitas.tscn")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
const CAPA_INTERACTUABLES: int = 4
const VELOCIDAD_INSTANTANEA: float = 100000.0
const ENFRIAMIENTO: float = 0.3

var _evento: EventoVelitas


func before_each() -> void:
	EstadoJuego.nueva_partida()
	_evento = ESCENA.instantiate() as EventoVelitas
	_evento.fecha = FECHA
	_evento.velocidad_elfos = VELOCIDAD_INSTANTANEA
	_evento.pausa_antes_de_encender = 0.0
	add_child_autofree(_evento)
	_evento.iniciar()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _recoger(cantidad: int) -> void:
	for _vuelta in cantidad:
		_evento.perdidas[0].interactuar()


func test_la_zona_de_entrega_es_interactuable_y_entrega_al_pulsar_e() -> void:
	var zona := _evento.get_node("ZonaEntrega") as ZonaEntregaVelitas
	assert_true(zona.is_in_group(&"interactuables"))
	assert_eq(zona.collision_layer, CAPA_INTERACTUABLES)
	_recoger(2)
	assert_true(zona.interactuar())
	assert_eq(_evento.velitas.size(), 2)


func test_la_zona_solo_devuelve_true_si_entrego_o_aviso_y_el_aviso_tiene_enfriamiento() -> void:
	var zona := _evento.get_node("ZonaEntrega") as ZonaEntregaVelitas
	_evento.enfriamiento_aviso = ENFRIAMIENTO
	assert_true(zona.interactuar(), "muestra el aviso de que llegó sin velitas")
	var globo: GloboDialogo = _evento.elfos[0].globo_actual()
	assert_false(zona.interactuar(), "en enfriamiento no hace nada")
	assert_eq(_evento.elfos[0].globo_actual(), globo, "el globo no parpadea")
	await wait_seconds(ENFRIAMIENTO + 0.1)
	assert_true(zona.interactuar())


func test_la_zona_no_responde_al_terminar_el_evento() -> void:
	var zona := _evento.get_node("ZonaEntrega") as ZonaEntregaVelitas
	_evento.finalizar()
	assert_false(zona.interactuar())
