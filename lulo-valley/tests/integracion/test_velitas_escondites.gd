extends GutTest
## Las velitas escondidas deben estar dentro del mapa, en terreno libre y al alcance del jugador.

const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const FICHA: DatosEventoFestivo = preload("res://datos/eventos/velitas.tres")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
const CAPA_MUROS: int = 1
const PASO: float = 16.0
const CUERPO: Vector2 = Vector2(12, 10)
const HOLGURA: float = 18.0
const ALCANCE_DEL_JUGADOR: float = 28.0
const DISTANCIA_A_OTROS_INTERACTUABLES: float = 24.0
const MINIMO_DE_CELDAS: int = 3000
const CAMPO: Rect2 = Rect2(0, 0, 192, 128)

var _granja: Node2D
var _evento: EventoVelitas


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA
	_granja = GRANJA.instantiate() as Node2D
	add_child_autofree(_granja)
	var gestor := _granja.get_node("GestorEventos") as GestorEventos
	gestor.lanzar_vista_previa(FICHA)
	_evento = _granja.get_node("Velitas") as EventoVelitas


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func _globales() -> Array[Vector2]:
	var puntos: Array[Vector2] = []
	for punto: Vector2 in _evento.puntos_escondite:
		puntos.append(_evento.global_position + punto)
	return puntos


func _libre(espacio: PhysicsDirectSpaceState2D, centro: Vector2, tamano: Vector2) -> bool:
	var forma := RectangleShape2D.new()
	forma.size = tamano
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	consulta.transform = Transform2D(0.0, centro)
	consulta.collision_mask = CAPA_MUROS
	return espacio.intersect_shape(consulta, 1).is_empty()


func _celdas_alcanzables(espacio: PhysicsDirectSpaceState2D, area: Rect2) -> Array[Vector2]:
	var inicio: Vector2 = (_granja.get_node("Jugador") as Node2D).global_position
	var visitadas: Dictionary = {inicio.snappedf(PASO): true}
	var pendientes: Array[Vector2] = [inicio.snappedf(PASO)]
	var vecinos: Array[Vector2] = [
		Vector2(PASO, 0), Vector2(-PASO, 0), Vector2(0, PASO), Vector2(0, -PASO)
	]
	var indice: int = 0
	while indice < pendientes.size():
		var actual: Vector2 = pendientes[indice]
		indice += 1
		for delta: Vector2 in vecinos:
			var siguiente: Vector2 = actual + delta
			if visitadas.has(siguiente) or not area.has_point(siguiente):
				continue
			visitadas[siguiente] = true
			if _libre(espacio, siguiente, CUERPO):
				pendientes.append(siguiente)
	return pendientes


func test_hay_una_posicion_de_escondite_por_cada_punto_del_camino() -> void:
	assert_eq(_evento.puntos_escondite.size(), _evento.puntos_velitas.size())
	assert_eq(_evento.puntos_escondite.size(), 10)


func test_todas_caen_dentro_de_los_bordes_del_mapa() -> void:
	var area: Rect2 = (_granja.get_node("BordesMapa") as BordesMapa).area
	for punto: Vector2 in _globales():
		assert_true(area.grow(-HOLGURA).has_point(punto), "fuera del mapa: %s" % punto)


func test_ninguna_cae_en_el_campo_que_se_oculta_en_temporada() -> void:
	var campo := Rect2((_granja.get_node("CampoCultivo") as Node2D).global_position, CAMPO.size)
	for punto: Vector2 in _globales():
		assert_false(campo.grow(HOLGURA).has_point(punto), "dentro del campo: %s" % punto)


func test_ninguna_cae_dentro_de_muros_ni_obstaculos() -> void:
	await wait_physics_frames(2)
	var espacio: PhysicsDirectSpaceState2D = _granja.get_world_2d().direct_space_state
	for punto: Vector2 in _globales():
		assert_true(_libre(espacio, punto, Vector2.ONE * HOLGURA * 2.0), "obstáculo en %s" % punto)


func test_ninguna_queda_pegada_a_otro_interactuable_que_no_sea_una_velita() -> void:
	for nodo: Node in get_tree().get_nodes_in_group(&"interactuables"):
		if nodo is VelitaPerdida or not nodo is Node2D:
			continue
		for punto: Vector2 in _globales():
			var distancia: float = (nodo as Node2D).global_position.distance_to(punto)
			assert_gt(distancia, DISTANCIA_A_OTROS_INTERACTUABLES, "junto a %s" % nodo.name)


func test_el_jugador_puede_llegar_caminando_hasta_todas() -> void:
	await wait_physics_frames(2)
	var espacio: PhysicsDirectSpaceState2D = _granja.get_world_2d().direct_space_state
	var area: Rect2 = (_granja.get_node("BordesMapa") as BordesMapa).area
	var celdas: Array[Vector2] = _celdas_alcanzables(espacio, area)
	assert_gt(celdas.size(), MINIMO_DE_CELDAS, "el recorrido debe cubrir buena parte del mapa")
	for punto: Vector2 in _globales():
		var cerca: bool = celdas.any(
			func(celda: Vector2) -> bool: return celda.distance_to(punto) <= ALCANCE_DEL_JUGADOR
		)
		assert_true(cerca, "inalcanzable: %s" % punto)


func test_estan_repartidas_por_la_granja_y_no_todas_juntas() -> void:
	var minimo: Vector2 = Vector2(INF, INF)
	var maximo: Vector2 = Vector2(-INF, -INF)
	for punto: Vector2 in _globales():
		minimo = minimo.min(punto)
		maximo = maximo.max(punto)
	assert_gt(maximo.x - minimo.x, 400.0)
	assert_gt(maximo.y - minimo.y, 300.0)
