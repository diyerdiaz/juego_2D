extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const FRAMES_CAMINATA: int = 400
const FRAMES_GALOPE: int = 600
const CAPA_MUROS: int = 1
const PAREDES_ESPERADAS: int = 4
const MARGEN_INICIAL: float = 40.0
const TOLERANCIA: float = 0.5


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _granja() -> Node2D:
	var granja := ESCENA.instantiate() as Node2D
	add_child_autofree(granja)
	return granja


func _bordes(granja: Node2D) -> BordesMapa:
	return granja.get_node("BordesMapa") as BordesMapa


func _cuerpo_dentro(cuerpo: Node2D, area: Rect2) -> bool:
	var forma := cuerpo.get_node("CollisionShape2D") as CollisionShape2D
	var tamano: Vector2 = (forma.shape as RectangleShape2D).size
	var caja := Rect2(forma.global_position - tamano / 2.0, tamano)
	return area.grow(TOLERANCIA).encloses(caja)


func _caminar_hacia_borde(direccion: Vector2) -> bool:
	var granja := _granja()
	var area: Rect2 = _bordes(granja).area
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.control_manual = false
	jugador.global_position = (
		area.get_center() + (area.size / 2.0 - Vector2.ONE * MARGEN_INICIAL) * direccion
	)
	await wait_physics_frames(2)
	jugador.entrada_externa = direccion
	await wait_physics_frames(FRAMES_CAMINATA)
	return _cuerpo_dentro(jugador, area)


func test_hay_cuatro_paredes_en_la_capa_de_muros() -> void:
	var bordes := _bordes(_granja())
	assert_true(bordes.get_collision_layer_value(CAPA_MUROS))
	var formas: Array[CollisionShape2D] = []
	for hijo: Node in bordes.get_children():
		if hijo is CollisionShape2D:
			formas.append(hijo as CollisionShape2D)
	assert_eq(formas.size(), PAREDES_ESPERADAS)
	for forma: CollisionShape2D in formas:
		assert_true(forma.shape is RectangleShape2D)


func test_las_paredes_rodean_el_area_sin_invadirla() -> void:
	var bordes := _bordes(_granja())
	for hijo: Node in bordes.get_children():
		var forma := hijo as CollisionShape2D
		var tamano: Vector2 = (forma.shape as RectangleShape2D).size
		var caja := Rect2(forma.position - tamano / 2.0, tamano)
		assert_false(caja.intersects(bordes.area), "la pared queda fuera del área")


func test_el_area_coincide_con_el_fondo_y_los_limites_de_camara() -> void:
	var granja := _granja()
	var fondo := granja.get_node("Fondo") as Sprite2D
	var area: Rect2 = _bordes(granja).area
	assert_eq(area.position, fondo.position)
	assert_eq(area.size, fondo.region_rect.size)
	assert_eq(Rect2i(area), (granja.get_node("LimitesCamara") as LimitesCamara).limites)


func test_el_interior_de_la_casa_no_queda_dentro_de_ninguna_pared() -> void:
	var granja := _granja()
	var bordes := _bordes(granja)
	var interior: Vector2 = (granja.get_node("Interior") as Node2D).global_position
	for hijo: Node in bordes.get_children():
		var forma := hijo as CollisionShape2D
		var tamano: Vector2 = (forma.shape as RectangleShape2D).size
		assert_false(Rect2(forma.global_position - tamano / 2.0, tamano).has_point(interior))


func test_el_jugador_se_detiene_en_el_borde_norte() -> void:
	assert_true(await _caminar_hacia_borde(Vector2.UP))


func test_el_jugador_se_detiene_en_el_borde_sur() -> void:
	assert_true(await _caminar_hacia_borde(Vector2.DOWN))


func test_el_jugador_se_detiene_en_el_borde_oeste() -> void:
	assert_true(await _caminar_hacia_borde(Vector2.LEFT))


func test_el_jugador_se_detiene_en_el_borde_este() -> void:
	assert_true(await _caminar_hacia_borde(Vector2.RIGHT))


func test_el_caballo_montado_no_sale_por_el_borde_norte() -> void:
	var granja := _granja()
	var caballo := granja.get_node("Caballo") as Caballo
	caballo.control_manual = false
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.control_manual = false
	jugador.global_position = caballo.global_position + Vector2(-40, 0)
	await wait_physics_frames(3)
	jugador.interactuar()
	await wait_physics_frames(2)
	assert_true(caballo.tiene_jinete())
	caballo.global_position = Vector2(
		caballo.global_position.x, _bordes(granja).area.position.y + MARGEN_INICIAL
	)
	await wait_physics_frames(2)
	caballo.entrada_externa = Vector2.UP
	await wait_physics_frames(FRAMES_GALOPE)
	assert_true(_cuerpo_dentro(caballo, _bordes(granja).area))


func test_entrar_y_salir_de_la_casa_sigue_funcionando() -> void:
	var granja := _granja()
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.control_manual = false
	var transicion := granja.get_node("TransicionDormir") as TransicionDormir
	transicion.duracion_fundido = 0.05
	transicion.duracion_texto = 0.05
	var puerta := granja.get_node("Casa/Puerta") as Puerta
	jugador.global_position = puerta.global_position + Vector2.DOWN * 20.0
	jugador.mirar_hacia(Vector2.UP)
	await wait_physics_frames(3)
	assert_true(jugador.interactuar())
	await wait_for_signal(transicion.transicion_terminada, 3.0)
	var entrada := granja.get_node("Interior/MarcadorEntrada") as Marker2D
	assert_eq(jugador.global_position, entrada.global_position)
