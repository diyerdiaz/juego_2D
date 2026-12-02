extends GutTest

const POSICION: Vector2 = Vector2(120, 80)
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 24}
const MEDIANOCHE: int = 24 * 60
const HORA_LIMITE: int = 26 * 60
const AMANECER: int = 30 * 60
const NOCHE_LARGA: int = AMANECER + 90

var _contenedor: Node2D
var _gestor: GestorEventos
var _datos: DatosEventoFestivo


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA
	_datos = DatosEventoFestivo.new()
	_datos.id = &"larga"
	_datos.nombre = "Noche larga"
	_datos.mes = 12
	_datos.dia = 24
	_datos.hora_inicio_juego = MEDIANOCHE
	_datos.escena = EventoDePrueba.crear_escena()
	_datos.posicion = POSICION
	_datos.extiende_noche_hasta = NOCHE_LARGA
	_contenedor = Node2D.new()
	add_child_autofree(_contenedor)
	_gestor = GestorEventos.new()
	_gestor.eventos = [_datos]
	_contenedor.add_child(_gestor)


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _evento() -> EventoDePrueba:
	return (
		(
			_contenedor
			. get_children()
			. filter(func(nodo: Node) -> bool: return nodo is EventoDePrueba)
			. front()
		)
		as EventoDePrueba
	)


func test_al_iniciar_el_evento_se_posterga_la_hora_limite() -> void:
	EstadoJuego.calendario.adelantar_a(MEDIANOCHE)
	_gestor.evaluar()
	assert_true(_gestor.esta_activo(&"larga"))
	assert_eq(EstadoJuego.calendario.hora_limite(), NOCHE_LARGA)


func test_no_manda_a_dormir_en_medio_del_evento() -> void:
	EstadoJuego.calendario.adelantar_a(MEDIANOCHE)
	_gestor.evaluar()
	EstadoJuego.calendario.adelantar_a(AMANECER)
	watch_signals(EstadoJuego.calendario)
	EstadoJuego.calendario.avanzar(1.0)
	assert_signal_not_emitted(EstadoJuego.calendario, "hora_limite_alcanzada")
	assert_eq(EstadoJuego.calendario.dia, 1)


func test_al_terminar_el_evento_se_restaura_el_limite_y_manda_a_dormir() -> void:
	EstadoJuego.calendario.adelantar_a(MEDIANOCHE)
	_gestor.evaluar()
	EstadoJuego.calendario.adelantar_a(AMANECER)
	_evento().terminar_ya()
	assert_eq(EstadoJuego.calendario.hora_limite(), HORA_LIMITE)
	watch_signals(EstadoJuego.calendario)
	EstadoJuego.calendario.avanzar(1.0)
	assert_signal_emit_count(EstadoJuego.calendario, "hora_limite_alcanzada", 1)


func test_una_vista_previa_retirada_restaura_el_limite() -> void:
	_gestor.lanzar_vista_previa(_datos)
	assert_eq(EstadoJuego.calendario.hora_limite(), NOCHE_LARGA)
	_gestor.lanzar_vista_previa(_datos)
	_gestor.free()
	assert_eq(EstadoJuego.calendario.hora_limite(), HORA_LIMITE)


func test_la_vista_previa_adelanta_a_medianoche_y_atraviesa_las_2() -> void:
	_gestor.lanzar_vista_previa(_datos)
	assert_eq(EstadoJuego.calendario.minutos_del_dia, MEDIANOCHE)
	EstadoJuego.calendario.adelantar_a(HORA_LIMITE + 30)
	_gestor.evaluar()
	assert_true(_gestor.esta_activo(&"larga"))
	assert_eq(EstadoJuego.calendario.dia, 1)


func test_un_evento_sin_noche_extendida_no_toca_el_limite() -> void:
	_datos.extiende_noche_hasta = 0
	EstadoJuego.calendario.adelantar_a(MEDIANOCHE)
	_gestor.evaluar()
	assert_eq(EstadoJuego.calendario.hora_limite(), HORA_LIMITE)
