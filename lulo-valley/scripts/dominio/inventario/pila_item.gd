class_name PilaItem
extends RefCounted
## Cantidad de un mismo ítem dentro de un espacio del inventario.

var item: DatosItem
var cantidad: int = 0


func _init(item_de_la_pila: DatosItem, cantidad_inicial: int) -> void:
	item = item_de_la_pila
	cantidad = cantidad_inicial


func hueco() -> int:
	return item.max_pila - cantidad
