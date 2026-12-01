class_name SelectorHerramientas
extends RefCounted

signal herramienta_cambiada(herramienta: Herramienta)

var _herramientas: Array[Herramienta]
var _indice: int = 0


func _init(herramientas: Array[Herramienta]) -> void:
	_herramientas = herramientas


func cantidad() -> int:
	return _herramientas.size()


func actual() -> Herramienta:
	return _herramientas[_indice]


func seleccionar(indice: int) -> void:
	if indice < 0 or indice >= _herramientas.size() or indice == _indice:
		return
	_indice = indice
	herramienta_cambiada.emit(actual())


func siguiente() -> void:
	_seleccionar_circular(_indice + 1)


func anterior() -> void:
	_seleccionar_circular(_indice - 1)


func _seleccionar_circular(indice: int) -> void:
	seleccionar(posmod(indice, _herramientas.size()))
