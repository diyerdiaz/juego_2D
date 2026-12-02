extends GutTest

const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const MEDIANOCHE: int = 24 * 60
const HORA_LIMITE: int = 26 * 60
const AMANECER: int = 30 * 60
const ESPERA: float = 20.0

var _granja: Node2D
var _gestor: GestorEventos
var _datos: DatosEventoFestivo
var _avisos_de_dormir: int = 0


func before_each() -> void:
	EstadoJuego.nueva_partida()
	_granja = GRANJA.instantiate() as Node2D
	add_child_autofree(_granja)
	_gestor = _granja.get_node("GestorEventos") as GestorEventos
	_datos = RegistroEventos.buscar(&"nochebuena")
	_avisos_de_dormir = 0
	BusEventos.dormir_solicitado.connect(_contar_aviso_de_dormir)


func after_each() -> void:
	BusEventos.dormir_solicitado.disconnect(_contar_aviso_de_dormir)
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _contar_aviso_de_dormir() -> void:
	_avisos_de_dormir += 1


func _evento() -> EventoNochebuena:
	return (
		(
			_granja
			. get_children()
			. filter(func(nodo: Node) -> bool: return nodo is EventoNochebuena)
			. front()
		)
		as EventoNochebuena
	)


func test_la_vista_previa_adelanta_a_las_12_y_muestra_solo_nochebuena() -> void:
	_gestor.lanzar_vista_previa(_datos)
	assert_eq(EstadoJuego.calendario.minutos_del_dia, MEDIANOCHE)
	assert_true(_gestor.esta_activo(&"nochebuena"))
	assert_eq(TemporadaNavidad.fecha_forzada["day"] as int, 24)
	assert_eq(TemporadaNavidad.fecha_forzada["month"] as int, 12)
	for otro: DatosEventoFestivo in _gestor.eventos:
		if otro.id != &"nochebuena":
			assert_false(_gestor.esta_activo(otro.id), String(otro.id))


func test_no_manda_a_dormir_a_las_2_ni_en_medio_de_la_noche() -> void:
	_gestor.lanzar_vista_previa(_datos)
	EstadoJuego.calendario.adelantar_a(HORA_LIMITE + 10)
	EstadoJuego.calendario.avanzar(5.0)
	EstadoJuego.calendario.adelantar_a(AMANECER - 1)
	EstadoJuego.calendario.avanzar(0.5)
	assert_eq(_avisos_de_dormir, 0)
	assert_eq(EstadoJuego.calendario.dia, 1)
	assert_true(_gestor.esta_activo(&"nochebuena"))


func test_la_noche_completa_termina_y_suelta_la_fecha_y_la_hora_limite() -> void:
	_gestor.lanzar_vista_previa(_datos)
	var evento: EventoNochebuena = _evento()
	evento.acelerar(40.0)
	await wait_until(func() -> bool: return evento.persecucion.pendientes() > 0, ESPERA)
	EstadoJuego.calendario.adelantar_a(AMANECER)
	await wait_until(func() -> bool: return evento.elfos.size() == 4, ESPERA)
	await wait_until(func() -> bool: return not _gestor.esta_activo(&"nochebuena"), ESPERA)
	assert_false(_gestor.esta_activo(&"nochebuena"))
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())
	assert_eq(EstadoJuego.calendario.hora_limite(), HORA_LIMITE)
