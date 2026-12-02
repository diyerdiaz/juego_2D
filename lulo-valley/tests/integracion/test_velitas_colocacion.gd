extends GutTest
## Colocación de las velitas entregadas: colores en ciclo y un elfo por velita sin pisarse.

const ESCENA: PackedScene = preload("res://scenes/eventos/velitas.tscn")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
const VELOCIDAD_INSTANTANEA: float = 100000.0
const ESPERA: float = 4.0
const DISTANCIA_AL_PUESTO: float = 1.0

var _evento: EventoVelitas


func before_each() -> void:
	EstadoJuego.nueva_partida()
	_evento = ESCENA.instantiate() as EventoVelitas
	_evento.fecha = FECHA
	_evento.velocidad_elfos = VELOCIDAD_INSTANTANEA
	_evento.pausa_antes_de_encender = 0.05
	add_child_autofree(_evento)
	_evento.iniciar()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _entregar_todas() -> void:
	for _vuelta in _evento.puntos_velitas.size():
		_evento.perdidas[0].interactuar()
	_evento.entregar()


func _todas_encendidas() -> bool:
	return _evento.velitas.all(func(velita: Velita) -> bool: return velita.esta_encendida())


func test_los_colores_de_las_velitas_se_repiten_en_ciclo() -> void:
	_entregar_todas()
	for indice: int in _evento.velitas.size():
		assert_eq(_evento.velitas[indice].color_indice, indice % Velita.CANTIDAD_COLORES)


func test_no_se_colocan_mas_velitas_que_puntos() -> void:
	_entregar_todas()
	assert_null(_evento.colocar_siguiente())
	assert_eq(_evento.velitas.size(), _evento.puntos_velitas.size())


func test_diez_velitas_entregadas_de_golpe_se_encienden_todas() -> void:
	_entregar_todas()
	await wait_until(_todas_encendidas, ESPERA)
	assert_true(_todas_encendidas())


func test_los_elfos_vuelven_a_su_puesto_junto_a_la_zona_de_entrega() -> void:
	_entregar_todas()
	await wait_until(_evento.esta_completado, ESPERA)
	await wait_seconds(0.3)
	for indice in _evento.elfos.size():
		var puesto: Vector2 = _evento.celebracion.posiciones[indice]
		assert_lt(_evento.elfos[indice].position.distance_to(puesto), DISTANCIA_AL_PUESTO)
