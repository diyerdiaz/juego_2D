extends GutTest
## Colocación de las velitas entregadas: colores en ciclo y un elfo por velita sin pisarse.

const ESCENA: PackedScene = preload("res://scenes/eventos/velitas.tscn")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
const VELOCIDAD_INSTANTANEA: float = 100000.0
const ESPERA: float = 4.0
const DISTANCIA_AL_PUESTO: float = 1.0
const VELOCIDAD_LENTA: float = 300.0
const VELOCIDAD_REGRESO: float = 60.0
const ESPERA_LENTA: float = 12.0
const ESCONDITES_REDUCIDOS: int = 5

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


func test_un_elfo_libre_vuelve_a_su_puesto_junto_a_la_zona_de_entrega() -> void:
	_evento.perdidas[0].interactuar()
	_evento.entregar()
	await wait_until(_todas_encendidas, ESPERA)
	await wait_seconds(0.3)
	var puesto: Vector2 = _evento.celebracion.posiciones[0]
	assert_lt(_evento.elfos[0].position.distance_to(puesto), DISTANCIA_AL_PUESTO)


func test_al_completarse_los_elfos_dejan_de_moverse() -> void:
	_evento.velocidad_elfos = VELOCIDAD_LENTA
	_entregar_todas()
	await wait_until(_evento.esta_completado, ESPERA_LENTA)
	var antes: Array[Vector2] = []
	for elfo: Elfo in _evento.elfos:
		antes.append(elfo.position)
	await wait_seconds(0.4)
	for indice in _evento.elfos.size():
		assert_eq(_evento.elfos[indice].position, antes[indice], "el elfo %d se deslizó" % indice)


func test_una_entrega_nueva_corta_el_regreso_del_elfo_y_lo_atiende_ya() -> void:
	_evento.velocidad_elfos = VELOCIDAD_REGRESO
	for _vuelta in _evento.elfos.size():
		_evento.perdidas[0].interactuar()
	_evento.entregar()
	await wait_until(func() -> bool: return _evento.elfo_regresa(_evento.elfos[0]), ESPERA_LENTA)
	_evento.perdidas[0].interactuar()
	_evento.entregar()
	assert_false(_evento.elfo_regresa(_evento.elfos[0]), "debe atender la velita nueva ya")


func test_si_hay_menos_escondites_que_puntos_el_reto_se_puede_ganar() -> void:
	var otro := ESCENA.instantiate() as EventoVelitas
	otro.fecha = FECHA
	otro.velocidad_elfos = VELOCIDAD_INSTANTANEA
	otro.pausa_antes_de_encender = 0.0
	otro.puntos_escondite = otro.puntos_escondite.slice(0, ESCONDITES_REDUCIDOS)
	add_child_autofree(otro)
	otro.iniciar()
	assert_eq(otro.busqueda.total(), ESCONDITES_REDUCIDOS)
	for _vuelta in ESCONDITES_REDUCIDOS:
		otro.perdidas[0].interactuar()
	otro.entregar()
	await wait_until(otro.esta_completado, ESPERA)
	assert_true(otro.esta_completado())
