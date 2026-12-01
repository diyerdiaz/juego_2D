class_name PlanoCerramiento
extends RefCounted
## Calcula los tramos de cerca del perímetro de un rectángulo de baldosas, con un hueco de portón.

enum Lado { ARRIBA, ABAJO, IZQUIERDA, DERECHA }

var area: Rect2i
var lado_porton: Lado
var inicio_porton: int
var ancho_porton: int


func _init(p_area: Rect2i, p_lado: Lado, p_inicio: int, p_ancho: int) -> void:
	area = p_area
	lado_porton = p_lado
	inicio_porton = p_inicio
	ancho_porton = p_ancho


func tramos() -> Array[TramoCerca]:
	var porton: Array[Vector2i] = baldosas_porton()
	var resultado: Array[TramoCerca] = []
	for baldosa: Vector2i in _perimetro():
		if not porton.has(baldosa):
			resultado.append(_tramo_en(baldosa))
	return resultado


## El índice se cuenta sin esquinas, desde la izquierda (lados horizontales) o desde arriba.
## Si el portón no cabe en el lado se recorta para no pisar esquinas ni salirse.
func baldosas_porton() -> Array[Vector2i]:
	var baldosas: Array[Vector2i] = []
	var ancho: int = clampi(ancho_porton, 0, _baldosas_sin_esquinas())
	var inicio: int = clampi(inicio_porton, 0, _baldosas_sin_esquinas() - ancho)
	for paso in ancho:
		baldosas.append(_baldosa_del_lado(inicio + paso + 1))
	return baldosas


func _baldosas_sin_esquinas() -> int:
	var horizontal: bool = lado_porton in [Lado.ARRIBA, Lado.ABAJO]
	return maxi((area.size.x if horizontal else area.size.y) - 2, 0)


func _baldosa_del_lado(indice: int) -> Vector2i:
	var ultima: Vector2i = area.end - Vector2i.ONE
	match lado_porton:
		Lado.ARRIBA:
			return Vector2i(area.position.x + indice, area.position.y)
		Lado.ABAJO:
			return Vector2i(area.position.x + indice, ultima.y)
		Lado.IZQUIERDA:
			return Vector2i(area.position.x, area.position.y + indice)
		_:
			return Vector2i(ultima.x, area.position.y + indice)


func _perimetro() -> Array[Vector2i]:
	var baldosas: Array[Vector2i] = []
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			if _es_borde_vertical(Vector2i(x, y)) or _es_borde_horizontal(Vector2i(x, y)):
				baldosas.append(Vector2i(x, y))
	return baldosas


func _es_borde_vertical(baldosa: Vector2i) -> bool:
	return baldosa.x == area.position.x or baldosa.x == area.end.x - 1


func _es_borde_horizontal(baldosa: Vector2i) -> bool:
	return baldosa.y == area.position.y or baldosa.y == area.end.y - 1


func _tramo_en(baldosa: Vector2i) -> TramoCerca:
	var derecha: bool = baldosa.x == area.end.x - 1
	var abajo: bool = baldosa.y == area.end.y - 1
	if _es_borde_vertical(baldosa) and _es_borde_horizontal(baldosa):
		return TramoCerca.new(baldosa, TramoCerca.Tipo.ESQUINA, derecha, abajo)
	if _es_borde_vertical(baldosa):
		return TramoCerca.new(baldosa, TramoCerca.Tipo.VERTICAL)
	return TramoCerca.new(baldosa, TramoCerca.Tipo.HORIZONTAL)
