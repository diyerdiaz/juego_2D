extends GutTest
## Las posiciones del reto (mesa, línea del bosque, entrada y huida de los Gruñones) están en
## datos, dentro de los bordes del mapa, fuera de muros y al alcance del jugador.

const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const FICHA: DatosEventoFestivo = preload("res://datos/eventos/alborada_diciembre.tres")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 1}
const HOLGURA: float = 18.0
const ALCANCE_DEL_JUGADOR: float = 28.0
const DISTANCIA_A_OTROS_INTERACTUABLES: float = 48.0
const CAMPO: Rect2 = Rect2(0, 0, 192, 128)
const MINIMO_DE_CELDAS: int = 3000

var _granja: Node2D
var _alborada: AlboradaDiciembre


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA
	_granja = GRANJA.instantiate() as Node2D
	add_child_autofree(_granja)
	(_granja.get_node("GestorEventos") as GestorEventos).lanzar_vista_previa(FICHA)
	_alborada = _granja.get_node("AlboradaDiciembre") as AlboradaDiciembre


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func _area() -> Rect2:
	return (_granja.get_node("BordesMapa") as BordesMapa).area


func _globales(puntos: PackedVector2Array) -> Array[Vector2]:
	var globales: Array[Vector2] = []
	for punto: Vector2 in puntos:
		globales.append(_alborada.global_position + punto)
	return globales


func _puntos_de_la_mesa() -> Array[Vector2]:
	return [(_alborada.get_node("MesaCasa") as Node2D).global_position]


func _puntos_del_bosque() -> Array[Vector2]:
	return _globales(_alborada.puntos_entrada_grunones) + _globales(_alborada.ruta_escape_grunones)


func _zona_global() -> Rect2:
	return Rect2(
		_alborada.global_position + _alborada.zona_grunones.position, _alborada.zona_grunones.size
	)


func test_todos_los_puntos_caen_dentro_de_los_bordes_del_mapa() -> void:
	var interior: Rect2 = _area().grow(-HOLGURA)
	for punto: Vector2 in _puntos_de_la_mesa() + _puntos_del_bosque():
		assert_true(interior.has_point(punto), "fuera del mapa: %s" % punto)
	assert_true(_area().encloses(_zona_global()), "la zona del bosque se sale del mapa")


func test_la_linea_del_bosque_cruza_el_mapa_dentro_de_sus_bordes() -> void:
	var linea := _alborada.get_node("LineaEmboscada") as Area2D
	var forma := (linea.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	var rect := Rect2(linea.global_position - forma.size / 2.0, forma.size)
	assert_true(_area().encloses(rect))
	assert_gt(rect.size.y, _area().size.y * 0.85, "debe cruzar casi todo el mapa de norte a sur")
	assert_gt(rect.position.x, 256.0, "después de la cerca")


func test_la_mesa_no_cae_en_el_campo_ni_en_muros() -> void:
	await wait_physics_frames(2)
	var espacio: PhysicsDirectSpaceState2D = _granja.get_world_2d().direct_space_state
	var campo := Rect2((_granja.get_node("CampoCultivo") as Node2D).global_position, CAMPO.size)
	for punto: Vector2 in _puntos_de_la_mesa():
		assert_false(campo.grow(HOLGURA).has_point(punto))
		var cuerpo: Vector2 = Vector2.ONE * HOLGURA
		var libre_arriba: bool = AlcanceMapa.libre(espacio, punto + Vector2(0, 40), cuerpo)
		assert_true(libre_arriba, "no queda sitio para pararse junto a la mesa")


func test_los_puntos_del_bosque_y_de_la_huida_estan_fuera_de_muros() -> void:
	await wait_physics_frames(2)
	var espacio: PhysicsDirectSpaceState2D = _granja.get_world_2d().direct_space_state
	for punto: Vector2 in _globales(_alborada.ruta_escape_grunones):
		var libre: bool = AlcanceMapa.libre(espacio, punto, Vector2.ONE * HOLGURA * 2.0)
		assert_true(libre, "obstáculo en la huida %s" % punto)


func test_el_jugador_llega_caminando_a_la_mesa_y_a_la_huida() -> void:
	await wait_physics_frames(2)
	var espacio: PhysicsDirectSpaceState2D = _granja.get_world_2d().direct_space_state
	var inicio: Vector2 = (_granja.get_node("Jugador") as Node2D).global_position
	var celdas: Array[Vector2] = AlcanceMapa.celdas_alcanzables(espacio, _area(), inicio)
	assert_gt(celdas.size(), MINIMO_DE_CELDAS)
	for punto: Vector2 in _puntos_de_la_mesa() + _globales(_alborada.ruta_escape_grunones):
		assert_true(AlcanceMapa.cerca_de_alguna(celdas, punto, ALCANCE_DEL_JUGADOR), "%s" % punto)
	var zona := (_alborada.get_node("ZonaEntrega") as Node2D).global_position
	assert_true(AlcanceMapa.cerca_de_alguna(celdas, zona, ALCANCE_DEL_JUGADOR))


func test_no_se_puede_llegar_a_los_elfos_sin_cruzar_la_linea_del_bosque() -> void:
	await wait_physics_frames(2)
	var espacio: PhysicsDirectSpaceState2D = _granja.get_world_2d().direct_space_state
	var linea := _alborada.get_node("LineaEmboscada") as Node2D
	var forma := (linea.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	var franja := Rect2(linea.global_position - forma.size / 2.0, forma.size).grow(8.0)
	var inicio: Vector2 = (_granja.get_node("Jugador") as Node2D).global_position
	var celdas: Array[Vector2] = AlcanceMapa.celdas_alcanzables(espacio, _area(), inicio, franja)
	var zona := (_alborada.get_node("ZonaEntrega") as Node2D).global_position
	assert_false(AlcanceMapa.cerca_de_alguna(celdas, zona, ALCANCE_DEL_JUGADOR))


func test_las_dos_zonas_de_e_no_se_pisan_con_otros_interactuables() -> void:
	var propias: Array[Node] = [
		_alborada.get_node("MesaCasa/ZonaMesa"), _alborada.get_node("ZonaEntrega")
	]
	for nodo: Node in get_tree().get_nodes_in_group(&"interactuables"):
		if nodo in propias or not nodo is Node2D:
			continue
		for zona: Node in propias:
			var distancia: float = (nodo as Node2D).global_position.distance_to(
				(zona as Node2D).global_position
			)
			assert_gt(distancia, DISTANCIA_A_OTROS_INTERACTUABLES, "junto a %s" % nodo.name)


func test_la_mesa_y_los_elfos_estan_lejos_entre_si() -> void:
	var mesa := (_alborada.get_node("MesaCasa/ZonaMesa") as Node2D).global_position
	var entrega := (_alborada.get_node("ZonaEntrega") as Node2D).global_position
	assert_gt(mesa.distance_to(entrega), 400.0)


func test_la_zona_de_huida_contiene_la_linea_y_el_punto_de_cruce() -> void:
	var cruce: Vector2 = (_alborada.get_node("LineaEmboscada") as Node2D).global_position
	assert_gt(_zona_global().end.x, cruce.x + 200.0)
	assert_gt(cruce.x, _zona_global().position.x - 1.0)
