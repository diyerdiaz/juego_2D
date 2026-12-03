extends GutTest
## El evento de José y María dentro de la granja real: ficha en el índice, choque con la novena del
## 16 resuelto (cartel distinto y a otra hora), F9, ruta transitable y elfos de la novena.

const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const FICHA: DatosEventoFestivo = preload("res://datos/eventos/novena_jose_maria.tres")
const FICHA_ALBORADA: DatosEventoFestivo = preload("res://datos/eventos/alborada_diciembre.tres")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 16}
const FECHA_17: Dictionary = {"year": 2026, "month": 12, "day": 17}
const HOLGURA: float = 18.0
const PASO_DE_MUESTREO: float = 16.0
const CUERPO: Vector2 = Vector2(12, 10)
const ALCANCE_A_PIE: float = 24.0

var _granja: Node2D
var _gestor: GestorEventos


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA
	_granja = GRANJA.instantiate() as Node2D
	add_child_autofree(_granja)
	_gestor = _granja.get_node("GestorEventos") as GestorEventos


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func _evento() -> NovenaJoseMaria:
	return _granja.get_node_or_null("NovenaJoseMaria") as NovenaJoseMaria


func _novena() -> Novena:
	return _granja.get_node("Novena") as Novena


func test_la_ficha_es_valida_el_16_de_diciembre_y_va_en_el_menu() -> void:
	assert_true(FICHA.es_valido())
	assert_eq([FICHA.mes, FICHA.dia, FICHA.dia_fin], [12, 16, 0])
	assert_eq(FICHA.nodo_anfitrion, &"Novena")
	assert_eq(FICHA.duracion_minutos, 0)
	assert_true(FICHA.extiende_la_noche())
	assert_not_null(RegistroEventos.buscar(FICHA.id))


func test_empieza_despues_del_cartel_de_la_novena_para_no_pisarlo() -> void:
	var novena: DatosEventoFestivo = RegistroEventos.buscar(&"novena")
	assert_gte(
		FICHA.hora_inicio_juego,
		novena.hora_inicio_juego + 30,
		"el cartel de la novena (6 s) ya se quitó antes del de José y María"
	)


func test_el_16_a_la_hora_de_la_novena_sale_su_cartel_y_mas_tarde_el_de_jose_y_maria() -> void:
	var cartel := _granja.get_node("CartelEvento") as CartelEvento
	EstadoJuego.calendario.adelantar_a(RegistroEventos.buscar(&"novena").hora_inicio_juego)
	_gestor.evaluar()
	assert_eq(cartel.texto_nombre(), RegistroEventos.buscar(&"novena").nombre)
	assert_null(_evento())
	EstadoJuego.calendario.adelantar_a(FICHA.hora_inicio_juego)
	_gestor.evaluar()
	assert_not_null(_evento())
	assert_eq(cartel.texto_nombre(), FICHA.nombre)
	assert_eq(cartel.texto_fecha(), "16 de diciembre")


func test_otros_dias_de_la_novena_no_sale_el_evento() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_17
	EstadoJuego.calendario.adelantar_a(FICHA.hora_inicio_juego)
	_gestor.evaluar()
	assert_null(_evento())


func test_la_vista_previa_recibe_a_la_novena_como_anfitrion_y_la_calla() -> void:
	_gestor.lanzar_vista_previa(FICHA)
	assert_eq(_evento().anfitrion, _novena())
	assert_true(_novena().en_espera())


func test_pasar_a_otra_vista_previa_no_deja_a_la_novena_muda() -> void:
	_gestor.lanzar_vista_previa(FICHA)
	_gestor.lanzar_vista_previa(FICHA_ALBORADA)
	await wait_physics_frames(2)
	assert_false(_novena().en_espera())


func test_la_vista_previa_de_la_novena_sigue_igual_y_no_esta_muda() -> void:
	_gestor.lanzar_vista_previa(RegistroEventos.buscar(&"novena"))
	assert_false(_novena().en_espera())
	assert_true(_novena().corriendo())


func test_el_evento_extiende_la_noche_y_la_suelta_al_terminar() -> void:
	_gestor.lanzar_vista_previa(FICHA)
	assert_eq(EstadoJuego.calendario.hora_limite(), FICHA.extiende_noche_hasta)
	_evento().finalizar()
	await wait_until(func() -> bool: return _evento() == null, 4.0)
	assert_eq(EstadoJuego.calendario.hora_limite(), Calendario.MINUTOS_HORA_LIMITE)


func test_la_ruta_esta_dentro_del_mapa_y_libre_de_muros() -> void:
	_gestor.lanzar_vista_previa(FICHA)
	await wait_physics_frames(2)
	var evento: NovenaJoseMaria = _evento()
	var area: Rect2 = (_granja.get_node("BordesMapa") as BordesMapa).area
	var espacio: PhysicsDirectSpaceState2D = _granja.get_world_2d().direct_space_state
	var puntos: Array[Vector2] = []
	for punto: Vector2 in evento.ruta:
		puntos.append(evento.global_position + punto)
	puntos.append(evento.global_position + evento.llegada_jose)
	puntos.append(evento.global_position + evento.llegada_maria)
	for punto: Vector2 in puntos:
		assert_true(area.grow(-HOLGURA).has_point(punto), "fuera del mapa: %s" % punto)
	var largo: float = evento.ruta_caminata.longitud()
	var distancia: float = 0.0
	while distancia <= largo:
		var lugar: Vector2 = evento.global_position + evento.ruta_caminata.posicion_en(distancia)
		assert_true(AlcanceMapa.libre(espacio, lugar, CUERPO), "obstáculo en %s" % lugar)
		distancia += PASO_DE_MUESTREO


func test_los_grunones_salen_sobre_la_ruta_en_sitio_alcanzable_a_pie() -> void:
	_gestor.lanzar_vista_previa(FICHA)
	await wait_physics_frames(2)
	var espacio: PhysicsDirectSpaceState2D = _granja.get_world_2d().direct_space_state
	var evento: NovenaJoseMaria = _evento()
	var area: Rect2 = (_granja.get_node("BordesMapa") as BordesMapa).area
	var jugador := _granja.get_node("Jugador") as Node2D
	var celdas: Array[Vector2] = AlcanceMapa.celdas_alcanzables(
		espacio, area, jugador.global_position
	)
	var largo: float = evento.ruta_caminata.longitud()
	for fraccion: float in evento.hitos_acecho:
		for adelante: bool in [true, false]:
			var local: Vector2 = evento.punto_de_aparicion(fraccion * largo, adelante)
			var salida: Vector2 = evento.global_position + local
			assert_true(area.grow(-HOLGURA).has_point(salida), "fuera del mapa: %s" % salida)
			assert_true(AlcanceMapa.libre(espacio, salida, CUERPO), "salida bloqueada: %s" % salida)
			assert_true(
				AlcanceMapa.cerca_de_alguna(celdas, salida, ALCANCE_A_PIE),
				"el jugador no llega a pie a %s" % salida
			)


func test_el_punto_de_salida_de_los_peregrinos_es_alcanzable_a_pie() -> void:
	_gestor.lanzar_vista_previa(FICHA)
	await wait_physics_frames(2)
	var espacio: PhysicsDirectSpaceState2D = _granja.get_world_2d().direct_space_state
	var evento: NovenaJoseMaria = _evento()
	var area: Rect2 = (_granja.get_node("BordesMapa") as BordesMapa).area
	var jugador := _granja.get_node("Jugador") as Node2D
	var celdas: Array[Vector2] = AlcanceMapa.celdas_alcanzables(
		espacio, area, jugador.global_position
	)
	assert_true(
		AlcanceMapa.cerca_de_alguna(celdas, evento.global_position + evento.ruta[0], ALCANCE_A_PIE)
	)
