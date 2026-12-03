class_name EscuchaAccion
extends Node
## Nodo de prueba: cuenta cuántas veces llega un evento de la acción como lo haría el juego.

var accion: StringName = &""
var recibidas: int = 0


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(accion):
		recibidas += 1
