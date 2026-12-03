class_name CoroNovena
extends RefCounted
## Turnos del canto: un verso a la vez, cada uno con la voz que le toca (por turnos).

const NINGUNA: int = -1

var _cantantes: int
var _versos: PackedStringArray
var _indice: int = 0


func _init(cantantes: int, versos: PackedStringArray) -> void:
	_cantantes = cantantes
	_versos = versos


func es_valido() -> bool:
	return _cantantes > 0 and not _versos.is_empty()


func total() -> int:
	return _versos.size()


func indice() -> int:
	return _indice


func terminado() -> bool:
	return not es_valido() or _indice >= _versos.size()


func verso_actual() -> String:
	return "" if terminado() else _versos[_indice]


func cantante_actual() -> int:
	return NINGUNA if terminado() else _indice % _cantantes


func avanzar() -> void:
	_indice = mini(_indice + 1, _versos.size())
