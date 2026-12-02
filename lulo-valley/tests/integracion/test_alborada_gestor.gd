extends GutTest
## La alborada dentro de la granja: el jugador cruza la línea de verdad, el cartel y la vista previa
## (F9) funcionan y cambiar de evento no deja nada suelto.

const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const FICHA: DatosEventoFestivo = preload("res://datos/eventos/alborada_diciembre.tres")
const FICHA_VELITAS: DatosEventoFestivo = preload("res://datos/eventos/velitas.tres")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 1}

var _granja: Node2D
var _gestor: GestorEventos
var _jugador: Jugador


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA
	_granja = GRANJA.instantiate() as Node2D
	add_child_autofree(_granja)
	_gestor = _granja.get_node("GestorEventos") as GestorEventos
	_jugador = _granja.get_node("Jugador") as Jugador
	_gestor.lanzar_vista_previa(FICHA)


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func _alborada() -> AlboradaDiciembre:
	return _granja.get_node_or_null("AlboradaDiciembre") as AlboradaDiciembre


func test_el_jugador_recoge_en_la_mesa_con_e() -> void:
	var zona := _alborada().get_node("MesaCasa/ZonaMesa") as Node2D
	_jugador.global_position = zona.global_position + Vector2(0, 36)
	_jugador.mirar_hacia(Vector2.UP)
	await wait_physics_frames(3)
	assert_true(_jugador.interactuar(), "E funciona junto a la mesa")
	assert_eq(_alborada().reto.en_mano(), 1)


func test_el_jugador_con_cervezas_cruza_la_linea_y_se_las_roban() -> void:
	var alborada: AlboradaDiciembre = _alborada()
	for _vuelta in 2:
		alborada.recoger_cerveza()
	var linea := alborada.get_node("LineaEmboscada") as Node2D
	_jugador.global_position = linea.global_position + Vector2(-60, -32)
	await wait_physics_frames(2)
	_jugador.global_position = linea.global_position + Vector2(0, -32)
	await wait_physics_frames(3)
	assert_eq(alborada.grunones.size(), 2)
	assert_eq(alborada.reto.en_mano(), 0)


func test_el_jugador_sin_cervezas_cruza_la_linea_sin_problema() -> void:
	var linea := _alborada().get_node("LineaEmboscada") as Node2D
	_jugador.global_position = linea.global_position + Vector2(0, -32)
	await wait_physics_frames(3)
	assert_eq(_alborada().grunones.size(), 0)


func test_el_jugador_montado_tambien_dispara_el_robo() -> void:
	var alborada: AlboradaDiciembre = _alborada()
	alborada.recoger_cerveza()
	var caballo := _granja.get_node("Caballo") as Caballo
	var linea := alborada.get_node("LineaEmboscada") as Node2D
	caballo.global_position = linea.global_position + Vector2(-60, -32)
	await wait_physics_frames(2)
	caballo.global_position = linea.global_position + Vector2(0, -32)
	await wait_physics_frames(3)
	assert_eq(alborada.grunones.size(), 1)


func test_la_noche_se_extiende_y_el_evento_no_se_cierra_por_tiempo() -> void:
	assert_eq(EstadoJuego.calendario.hora_limite(), FICHA.extiende_noche_hasta)
	EstadoJuego.calendario.adelantar_a(Calendario.MINUTOS_HORA_LIMITE + 30)
	_gestor.evaluar()
	assert_true(_gestor.esta_activo(FICHA.id))
	assert_false(_alborada().esta_terminando())


func test_f9_hacia_otro_evento_no_deja_nada_suelto() -> void:
	var alborada: AlboradaDiciembre = _alborada()
	for _vuelta in 2:
		alborada.recoger_cerveza()
	alborada.emboscar((alborada.get_node("LineaEmboscada") as Node2D).global_position)
	_gestor.lanzar_vista_previa(FICHA_VELITAS)
	await wait_physics_frames(2)
	assert_null(_alborada(), "la alborada se retiró")
	assert_false(_gestor.esta_activo(FICHA.id))
	assert_eq(get_tree().get_nodes_in_group(&"interactuables").filter(_es_de_la_alborada).size(), 0)
	assert_false(_jugador.movimiento_bloqueado)
	assert_eq(
		TemporadaNavidad.fecha_forzada["day"] as int, 7, "la fecha forzada es la del nuevo evento"
	)
	assert_eq(EstadoJuego.calendario.hora_limite(), FICHA_VELITAS.extiende_noche_hasta)


func test_f9_hacia_un_evento_corto_suelta_fecha_y_hora_limite() -> void:
	_gestor.lanzar_vista_previa(RegistroEventos.buscar(&"anio_nuevo"))
	await wait_physics_frames(2)
	assert_null(_alborada())
	assert_eq(EstadoJuego.calendario.hora_limite(), Calendario.MINUTOS_HORA_LIMITE)


func test_la_vista_previa_anuncia_con_el_cartel_de_la_fecha() -> void:
	var cartel := _granja.get_node("CartelEvento") as CartelEvento
	assert_true(cartel.esta_visible())
	assert_eq(cartel.texto_nombre(), FICHA.nombre)
	assert_eq(cartel.texto_fecha(), "1 de diciembre")


func _es_de_la_alborada(nodo: Node) -> bool:
	return is_instance_valid(nodo) and nodo.get_path().get_concatenated_names().contains("Alborada")
