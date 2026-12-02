class_name BusquedaVelitas
extends RefCounted
## Estado del reto del Día de las velitas, sin nodos: las velitas se encuentran, se llevan en
## la mano y se entregan a los elfos (todas las que lleve de una vez). El reto termina cuando
## se han entregado todas.

var _total: int
var _encontradas: int = 0
var _entregadas: int = 0


func _init(cantidad_velitas: int) -> void:
	_total = maxi(cantidad_velitas, 0)


func total() -> int:
	return _total


func encontradas() -> int:
	return _encontradas


func entregadas() -> int:
	return _entregadas


func en_mano() -> int:
	return _encontradas - _entregadas


func faltan_por_encontrar() -> int:
	return _total - _encontradas


func esta_completado() -> bool:
	return _total > 0 and _entregadas == _total


func texto_contador() -> String:
	return "%d / %d" % [_entregadas, _total]


## Encuentra una velita y se la queda en la mano. False si ya no queda ninguna por encontrar.
func recoger() -> bool:
	if _encontradas >= _total:
		return false
	_encontradas += 1
	return true


## Entrega todas las velitas que lleva en la mano y devuelve cuántas fueron.
func entregar() -> int:
	var entregadas_ahora: int = en_mano()
	_entregadas += entregadas_ahora
	return entregadas_ahora
