class_name InventarioDePrueba
extends RefCounted
## Atajos para armar inventarios en los tests.

const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")


static func con_semillas(cantidad: int = 10) -> Inventario:
	var inventario := Inventario.new()
	inventario.agregar(LULO.item_semilla, cantidad)
	return inventario
