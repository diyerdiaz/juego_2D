class_name AlcanceMapa
extends RefCounted
## Consultas de física para los tests de posiciones: ¿hay muros en un punto? ¿puede llegar el
## jugador caminando? (búsqueda en anchura sobre celdas libres de la capa de muros).

const CAPA_MUROS: int = 1
const PASO: float = 16.0
const CUERPO: Vector2 = Vector2(12, 10)


static func libre(espacio: PhysicsDirectSpaceState2D, centro: Vector2, tamano: Vector2) -> bool:
	var forma := RectangleShape2D.new()
	forma.size = tamano
	var consulta := PhysicsShapeQueryParameters2D.new()
	consulta.shape = forma
	consulta.transform = Transform2D(0.0, centro)
	consulta.collision_mask = CAPA_MUROS
	return espacio.intersect_shape(consulta, 1).is_empty()


## Celdas a las que se llega desde `inicio` sin cruzar muros ni la franja `bloqueada`.
static func celdas_alcanzables(
	espacio: PhysicsDirectSpaceState2D, area: Rect2, inicio: Vector2, bloqueada: Rect2 = Rect2()
) -> Array[Vector2]:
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
			if bloqueada.has_point(siguiente):
				continue
			if libre(espacio, siguiente, CUERPO):
				pendientes.append(siguiente)
	return pendientes


static func cerca_de_alguna(celdas: Array[Vector2], punto: Vector2, alcance: float) -> bool:
	return celdas.any(func(celda: Vector2) -> bool: return celda.distance_to(punto) <= alcance)
