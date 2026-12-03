class_name RutaCaminata
extends RefCounted
## Camino de tramos rectos: dada una distancia recorrida, dice dónde se está y hacia dónde se mira.

var _puntos: PackedVector2Array
var _longitud: float = 0.0


func _init(puntos: PackedVector2Array) -> void:
	_puntos = puntos
	for indice in range(1, _puntos.size()):
		_longitud += _puntos[indice - 1].distance_to(_puntos[indice])


func es_valida() -> bool:
	return _puntos.size() >= 2 and _longitud > 0.0


func longitud() -> float:
	return _longitud


func posicion_en(distancia: float) -> Vector2:
	if _puntos.is_empty():
		return Vector2.ZERO
	var restante: float = clampf(distancia, 0.0, _longitud)
	for indice in range(1, _puntos.size()):
		var largo: float = _puntos[indice - 1].distance_to(_puntos[indice])
		if restante <= largo and largo > 0.0:
			return _puntos[indice - 1].lerp(_puntos[indice], restante / largo)
		restante -= largo
	return _puntos[_puntos.size() - 1]


func direccion_en(distancia: float) -> Vector2:
	var restante: float = clampf(distancia, 0.0, _longitud)
	var direccion: Vector2 = Vector2.ZERO
	for indice in range(1, _puntos.size()):
		var tramo: Vector2 = _puntos[indice] - _puntos[indice - 1]
		if tramo.length() > 0.0:
			direccion = tramo.normalized()
		restante -= tramo.length()
		if restante < 0.0:
			break
	return direccion
