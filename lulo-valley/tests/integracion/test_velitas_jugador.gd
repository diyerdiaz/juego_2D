extends GutTest
## Con un Jugador real frente a la zona de entrega, E (ZonaInteraccion) entrega las velitas.

const EVENTO: PackedScene = preload("res://scenes/eventos/velitas.tscn")
const JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
const POSICION_EVENTO: Vector2 = Vector2(96, 64)
const FRENTE_A_LOS_ELFOS: Vector2 = Vector2(-46, 0)
const VELITAS_QUE_LLEVA: int = 3

var _evento: EventoVelitas
var _jugador: Jugador


func before_each() -> void:
	EstadoJuego.nueva_partida()
	var mundo := Node2D.new()
	add_child_autofree(mundo)
	_evento = EVENTO.instantiate() as EventoVelitas
	_evento.fecha = FECHA
	_evento.position = POSICION_EVENTO
	mundo.add_child(_evento)
	_evento.iniciar()
	_jugador = JUGADOR.instantiate() as Jugador
	_jugador.control_manual = false
	mundo.add_child(_jugador)


func after_each() -> void:
	EstadoJuego.nueva_partida()


func test_e_frente_a_los_elfos_entrega_las_velitas_que_lleva() -> void:
	for _vuelta in VELITAS_QUE_LLEVA:
		_evento.perdidas[0].interactuar()
	var zona_entrega := _evento.get_node("ZonaEntrega") as Node2D
	_jugador.global_position = zona_entrega.global_position + FRENTE_A_LOS_ELFOS
	_jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)
	var zona := _jugador.get_node("ZonaInteraccion") as ZonaInteraccion
	assert_true(zona.interactuar())
	assert_eq(_evento.velitas.size(), VELITAS_QUE_LLEVA)
	assert_eq(_evento.busqueda.entregadas(), VELITAS_QUE_LLEVA)
