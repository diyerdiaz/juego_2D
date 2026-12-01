extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const FRAMES_CAMINATA: int = 90
const LADO: int = MedidasMundo.LADO_BALDOSA
const SIN_LIMITE: int = -10000000


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _granja() -> Node2D:
	var granja := ESCENA.instantiate() as Node2D
	add_child_autofree(granja)
	return granja


func _caminar(granja: Node2D, desde: Vector2, direccion: Vector2) -> Vector2:
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.control_manual = false
	jugador.global_position = desde
	await wait_physics_frames(2)
	jugador.entrada_externa = direccion
	await wait_physics_frames(FRAMES_CAMINATA)
	jugador.entrada_externa = Vector2.ZERO
	return jugador.global_position


func test_el_jugador_no_atraviesa_la_cerca_del_sur() -> void:
	var granja := _granja()
	var cerramiento := granja.get_node("Cerramiento") as Cerramiento
	var borde_sur: int = MedidasMundo.a_pixeles(cerramiento.area).end.y - LADO
	var final: Vector2 = await _caminar(granja, Vector2(48, 100), Vector2.DOWN)
	assert_lt(final.y, borde_sur, "la cerca lo detiene")
	assert_gt(final.y, 100.0, "pero sí avanzó hasta ella")


func test_el_jugador_no_atraviesa_la_cerca_del_este_fuera_del_porton() -> void:
	var granja := _granja()
	var cerramiento := granja.get_node("Cerramiento") as Cerramiento
	var borde_este: int = MedidasMundo.a_pixeles(cerramiento.area).end.x - LADO
	var final: Vector2 = await _caminar(granja, Vector2(200, 80), Vector2.RIGHT)
	assert_lt(final.x, borde_este)


func test_el_jugador_sale_por_el_porton() -> void:
	var granja := _granja()
	var cerramiento := granja.get_node("Cerramiento") as Cerramiento
	var porton: Array[Vector2i] = cerramiento.baldosas_porton()
	var fila: float = MedidasMundo.centro_de(porton[0]).y + LADO / 2.0
	var borde_este: int = MedidasMundo.a_pixeles(cerramiento.area).end.x
	var final: Vector2 = await _caminar(granja, Vector2(200, fila), Vector2.RIGHT)
	assert_gt(final.x, borde_este + LADO, "cruzó la línea de la cerca")


func test_el_sendero_arranca_en_el_porton_y_llega_al_bosque() -> void:
	var granja := _granja()
	var sendero := granja.get_node("Sendero") as Sendero
	var cerramiento := granja.get_node("Cerramiento") as Cerramiento
	for baldosa: Vector2i in cerramiento.baldosas_porton():
		assert_true(sendero.contiene(baldosa), "el sendero cruza el portón")
	var bosque := granja.get_node("BosqueEste") as Bosque
	var termina_en_bosque: bool = false
	for baldosa: Vector2i in sendero.baldosas():
		termina_en_bosque = termina_en_bosque or bosque.area.has_point(baldosa)
	assert_true(termina_en_bosque)


func test_ningun_arbol_bloquea_el_sendero() -> void:
	var granja := _granja()
	var sendero := granja.get_node("Sendero") as Sendero
	for nombre: String in ["BosqueNorte", "BosqueEste"]:
		for colocacion: ColocacionBosque in (granja.get_node(nombre) as Bosque).colocaciones:
			assert_false(
				sendero.contiene(colocacion.baldosa), "%s %s" % [nombre, colocacion.baldosa]
			)


func test_el_bosque_esta_fuera_de_la_cerca() -> void:
	var granja := _granja()
	var cerca: Rect2i = (granja.get_node("Cerramiento") as Cerramiento).area
	for nombre: String in ["BosqueNorte", "BosqueEste"]:
		for colocacion: ColocacionBosque in (granja.get_node(nombre) as Bosque).colocaciones:
			assert_false(cerca.has_point(colocacion.baldosa))


func test_el_mundo_ordena_por_profundidad() -> void:
	var granja := _granja()
	assert_true(granja.y_sort_enabled)
	for nombre: String in ["Cerramiento", "BosqueNorte", "BosqueEste"]:
		assert_true((granja.get_node(nombre) as Node2D).y_sort_enabled, nombre)


func test_el_suelo_se_dibuja_debajo_de_los_objetos() -> void:
	var granja := _granja()
	for nombre: String in ["Fondo", "CampoCultivo", "Sendero"]:
		assert_lt((granja.get_node(nombre) as Node2D).z_index, 0, nombre)


func test_la_camara_queda_limitada_al_mapa() -> void:
	var granja := _granja()
	var limites := granja.get_node("LimitesCamara") as LimitesCamara
	var camara := granja.get_node("Jugador/Camera2D") as Camera2D
	await wait_process_frames(2)
	assert_eq(camara.limit_left, limites.limites.position.x)
	assert_eq(camara.limit_top, limites.limites.position.y)
	assert_eq(camara.limit_right, limites.limites.end.x)
	assert_eq(camara.limit_bottom, limites.limites.end.y)


func test_los_limites_cubren_cerca_bosques_y_el_fondo() -> void:
	var granja := _granja()
	var limites: Rect2i = (granja.get_node("LimitesCamara") as LimitesCamara).limites
	for nombre: String in ["Cerramiento", "BosqueNorte", "BosqueEste"]:
		var area: Rect2i = (granja.get_node(nombre) as Node).get("area")
		assert_true(limites.encloses(MedidasMundo.a_pixeles(area)), nombre)
	var fondo := granja.get_node("Fondo") as Sprite2D
	assert_eq(Vector2i(fondo.position), limites.position)
	assert_eq(Vector2i(fondo.region_rect.size), limites.size)


func test_en_el_interior_la_camara_se_libera_de_los_limites() -> void:
	var granja := _granja()
	var jugador := granja.get_node("Jugador") as Jugador
	var camara := granja.get_node("Jugador/Camera2D") as Camera2D
	jugador.global_position = (granja.get_node("Interior") as Node2D).global_position
	await wait_process_frames(2)
	assert_eq(camara.limit_left, SIN_LIMITE)
	assert_eq(camara.limit_bottom, -SIN_LIMITE)


func test_el_lado_del_porton_es_el_este() -> void:
	var granja := _granja()
	var cerramiento := granja.get_node("Cerramiento") as Cerramiento
	assert_eq(cerramiento.lado_porton, PlanoCerramiento.Lado.DERECHA)


func test_el_interior_de_la_casa_queda_fuera_de_los_limites() -> void:
	var granja := _granja()
	var limites: Rect2i = (granja.get_node("LimitesCamara") as LimitesCamara).limites
	var interior := granja.get_node("Interior") as Node2D
	assert_false(limites.has_point(Vector2i(interior.global_position)))


func test_los_limites_solo_se_reasignan_al_cambiar_de_zona() -> void:
	var granja := _granja()
	var camara := granja.get_node("Jugador/Camera2D") as Camera2D
	await wait_process_frames(2)
	camara.limit_left = 7
	await wait_process_frames(2)
	assert_eq(camara.limit_left, 7, "sin cambio de zona no se reasigna")
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.global_position = (granja.get_node("Interior") as Node2D).global_position
	await wait_process_frames(2)
	assert_eq(camara.limit_left, SIN_LIMITE)
	jugador.global_position = Vector2.ZERO
	await wait_process_frames(2)
	assert_eq(
		camara.limit_left, (granja.get_node("LimitesCamara") as LimitesCamara).limites.position.x
	)
