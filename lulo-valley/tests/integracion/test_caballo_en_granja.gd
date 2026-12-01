extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const CAPA_MUROS: int = 1
const FRAMES_GALOPE: int = 240
const ESPERA_ANIMACION: float = 2.0
const TOPE_CUADROS: int = 600
const MARGEN_FUERA_DE_CERCA: float = 64.0


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _granja() -> Node2D:
	var granja := ESCENA.instantiate() as Node2D
	add_child_autofree(granja)
	return granja


func _caballo(granja: Node2D) -> Caballo:
	return granja.get_node("Caballo") as Caballo


func _jugador(granja: Node2D) -> Jugador:
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.control_manual = false
	return jugador


func _montar(granja: Node2D) -> Caballo:
	var caballo: Caballo = _caballo(granja)
	caballo.control_manual = false
	var jugador: Jugador = _jugador(granja)
	jugador.global_position = caballo.global_position + Vector2(-40, 0)
	await wait_physics_frames(3)
	jugador.interactuar()
	await wait_physics_frames(2)
	return caballo


func _galopar(caballo: Caballo, direccion: Vector2, cuadros: int) -> void:
	caballo.entrada_externa = direccion
	await wait_physics_frames(cuadros)
	caballo.entrada_externa = Vector2.ZERO


func _galopar_hasta_x(caballo: Caballo, x: float) -> void:
	caballo.entrada_externa = Vector2.RIGHT
	for _i in TOPE_CUADROS:
		if caballo.global_position.x >= x:
			break
		await wait_physics_frames(1)
	caballo.entrada_externa = Vector2.ZERO


func test_la_granja_tiene_un_caballo_hijo_directo_que_no_vaga() -> void:
	var granja := _granja()
	var caballo := _caballo(granja)
	assert_not_null(caballo)
	assert_eq(caballo.get_parent(), granja)
	assert_false(caballo.vagar, "se queda en su sitio y no sale del lote")


func test_el_caballo_esta_en_el_pasto_dentro_de_la_cerca_cerca_del_porton() -> void:
	var granja := _granja()
	var caballo := _caballo(granja)
	var cerramiento := granja.get_node("Cerramiento") as Cerramiento
	var lote: Rect2i = MedidasMundo.a_pixeles(cerramiento.area)
	var centro := Vector2i(caballo.global_position)
	assert_true(lote.grow(-MedidasMundo.LADO_BALDOSA).has_point(centro), "dentro de la cerca")
	var porton: Vector2 = MedidasMundo.centro_de(cerramiento.baldosas_porton()[0])
	assert_lt(caballo.global_position.distance_to(porton), 4.0 * MedidasMundo.LADO_BALDOSA)
	var campo := granja.get_node("CampoCultivo") as CampoCultivo
	var terreno := Rect2i(Vector2i(campo.position), Vector2i(campo.columnas, campo.filas) * 32)
	assert_false(terreno.has_point(centro), "fuera del campo de cultivo")


func test_el_caballo_no_nace_sobre_ninguna_colision() -> void:
	var granja := _granja()
	var caballo := _caballo(granja)
	await wait_physics_frames(2)
	var forma := caballo.get_node("CollisionShape2D") as CollisionShape2D
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma.shape
	consulta.transform = forma.global_transform
	consulta.collision_mask = CAPA_MUROS
	var choques: Array[Dictionary] = caballo.get_world_2d().direct_space_state.intersect_shape(
		consulta
	)
	assert_true(choques.is_empty(), "sin muros ni objetos bajo el caballo")
	var casa := granja.get_node("Casa") as Node2D
	assert_gt(caballo.global_position.distance_to(casa.global_position), 96.0)


func test_el_jugador_puede_montar_el_caballo_de_la_granja() -> void:
	var granja := _granja()
	var caballo: Caballo = await _montar(granja)
	assert_true(caballo.tiene_jinete())
	assert_true(_jugador(granja).esta_entregado())


func test_montado_sale_por_el_porton_y_galopa_por_el_sendero_sin_atascarse() -> void:
	var granja := _granja()
	var caballo: Caballo = await _montar(granja)
	var cerramiento := granja.get_node("Cerramiento") as Cerramiento
	var este: float = MedidasMundo.a_pixeles(cerramiento.area).end.x
	await _galopar_hasta_x(caballo, este + MARGEN_FUERA_DE_CERCA)
	assert_gt(caballo.global_position.x, este + MARGEN_FUERA_DE_CERCA - 1.0, "salió por el portón")
	var sendero := granja.get_node("Sendero") as Sendero
	var columna: float = (sendero.tramos.back() as Rect2i).get_center().x * 32.0
	await _galopar_hasta_x(caballo, columna)
	var y_antes: float = caballo.global_position.y
	await _galopar(caballo, Vector2.UP, FRAMES_GALOPE / 2)
	assert_lt(caballo.global_position.y, y_antes - 128.0, "sube por el sendero hacia el bosque")
	assert_almost_eq(caballo.global_position.x, columna, 24.0, "sigue en el sendero")


func test_al_desmontar_el_jugador_recupera_el_control() -> void:
	var granja := _granja()
	var caballo: Caballo = await _montar(granja)
	var jugador := _jugador(granja)
	assert_true(caballo.desmontar())
	await wait_physics_frames(2)
	assert_false(jugador.esta_entregado())
	assert_true(jugador.visible)
	assert_false(caballo.tiene_jinete())
	await wait_until(func() -> bool: return not jugador.movimiento_bloqueado, ESPERA_ANIMACION)
	jugador.entrada_externa = Vector2.LEFT
	var antes: float = jugador.global_position.x
	await wait_physics_frames(10)
	assert_lt(jugador.global_position.x, antes, "el jugador vuelve a moverse")
