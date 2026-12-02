extends GutTest

const FICHA: DatosEventoFestivo = preload("res://datos/eventos/velitas.tres")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
const ANOCHECER: int = 18 * 60
const HORA_LIMITE: int = 26 * 60
const VELOCIDAD_INSTANTANEA: float = 100000.0


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func _gestor_con(fichas: Array[DatosEventoFestivo]) -> GestorEventos:
	var contenedor := Node2D.new()
	add_child_autofree(contenedor)
	var gestor := GestorEventos.new()
	gestor.eventos = fichas
	contenedor.add_child(gestor)
	return gestor


func test_la_ficha_es_el_7_de_diciembre_al_anochecer() -> void:
	assert_true(FICHA.es_valido())
	assert_eq(FICHA.id, &"velitas")
	assert_eq(FICHA.mes, 12)
	assert_eq(FICHA.dia, 7)
	assert_eq(FICHA.hora_inicio_juego, ANOCHECER)
	assert_eq(FICHA.duracion_minutos, 0, "no hay prisa: termina cuando acaba el reto")
	assert_true(FICHA.extiende_la_noche(), "no manda a dormir a las 2:00 mientras se busca")
	assert_gt(FICHA.extiende_noche_hasta, HORA_LIMITE)


func test_la_ficha_esta_en_el_indice_y_en_el_menu() -> void:
	assert_not_null(RegistroEventos.buscar(&"velitas"))
	var ids: Array[StringName] = []
	for datos: DatosEventoFestivo in RegistroEventos.cargar_todos():
		ids.append(datos.id)
	assert_has(ids, &"velitas")


func test_el_gestor_las_lanza_el_7_de_diciembre_al_anochecer_y_no_antes() -> void:
	var gestor: GestorEventos = _gestor_con([FICHA] as Array[DatosEventoFestivo])
	TemporadaNavidad.fecha_forzada = FECHA
	EstadoJuego.calendario.adelantar_a(ANOCHECER - 1)
	gestor.evaluar()
	assert_false(gestor.esta_activo(&"velitas"))
	EstadoJuego.calendario.adelantar_a(ANOCHECER)
	gestor.evaluar()
	assert_true(gestor.esta_activo(&"velitas"))
	var evento := gestor.contenedor.get_node_or_null("Velitas") as EventoVelitas
	assert_not_null(evento)
	assert_eq(evento.position, FICHA.posicion)


func test_a_las_2_de_la_madrugada_no_manda_a_dormir_con_velitas_pendientes() -> void:
	var gestor: GestorEventos = _gestor_con([FICHA] as Array[DatosEventoFestivo])
	TemporadaNavidad.fecha_forzada = FECHA
	EstadoJuego.calendario.adelantar_a(ANOCHECER)
	gestor.evaluar()
	EstadoJuego.calendario.adelantar_a(HORA_LIMITE - 1)
	watch_signals(EstadoJuego.calendario)
	EstadoJuego.calendario.avanzar(120.0)
	gestor.evaluar()
	assert_signal_not_emitted(EstadoJuego.calendario, "hora_limite_alcanzada")
	assert_eq(EstadoJuego.calendario.dia, 1)
	assert_true(gestor.esta_activo(&"velitas"), "el gestor no lo cierra por tiempo")


func test_al_pasar_a_otro_evento_con_f9_no_quedan_velitas_sueltas() -> void:
	var nochebuena: DatosEventoFestivo = RegistroEventos.buscar(&"nochebuena")
	var gestor: GestorEventos = _gestor_con([FICHA, nochebuena] as Array[DatosEventoFestivo])
	gestor.lanzar_vista_previa(FICHA)
	assert_gt(get_tree().get_nodes_in_group(&"interactuables").size(), 0)
	gestor.lanzar_vista_previa(nochebuena)
	await wait_physics_frames(2)
	for nodo: Node in get_tree().get_nodes_in_group(&"interactuables"):
		assert_false(nodo is VelitaPerdida)
		assert_false(nodo is ZonaEntregaVelitas)


func test_f9_hacia_otro_evento_suelta_la_fecha_de_las_velitas() -> void:
	var nochebuena: DatosEventoFestivo = RegistroEventos.buscar(&"nochebuena")
	var gestor: GestorEventos = _gestor_con([FICHA, nochebuena] as Array[DatosEventoFestivo])
	gestor.lanzar_vista_previa(FICHA)
	gestor.lanzar_vista_previa(nochebuena)
	assert_false(gestor.esta_activo(&"velitas"))
	assert_eq(TemporadaNavidad.fecha_forzada["day"] as int, 24)


func test_dormir_cierra_la_vista_previa_y_suelta_la_fecha_forzada() -> void:
	var gestor: GestorEventos = _gestor_con([FICHA] as Array[DatosEventoFestivo])
	gestor.lanzar_vista_previa(FICHA)
	EstadoJuego.calendario.dormir()
	gestor.evaluar()
	await wait_for_signal(gestor.evento_finalizado, 3.0)
	assert_false(gestor.esta_activo(&"velitas"))
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())
	assert_eq(EstadoJuego.calendario.hora_limite(), HORA_LIMITE)


func test_completar_el_reto_con_el_gestor_restaura_la_hora_limite() -> void:
	var gestor: GestorEventos = _gestor_con([FICHA] as Array[DatosEventoFestivo])
	TemporadaNavidad.fecha_forzada = FECHA
	EstadoJuego.calendario.adelantar_a(ANOCHECER)
	gestor.evaluar()
	assert_gt(EstadoJuego.calendario.hora_limite(), HORA_LIMITE)
	var evento := gestor.contenedor.get_node("Velitas") as EventoVelitas
	evento.velocidad_elfos = VELOCIDAD_INSTANTANEA
	evento.pausa_antes_de_encender = 0.0
	evento.pausa_tras_celebrar = 0.1
	for _vuelta in evento.puntos_velitas.size():
		evento.perdidas[0].interactuar()
	evento.entregar()
	await wait_for_signal(gestor.evento_finalizado, 5.0)
	assert_false(gestor.esta_activo(&"velitas"))
	assert_eq(EstadoJuego.calendario.hora_limite(), HORA_LIMITE)
