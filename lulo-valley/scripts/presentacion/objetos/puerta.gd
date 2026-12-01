class_name Puerta
extends Area2D
## Puerta interactuable: pide trasladar al jugador al destino por el bus. No conoce al jugador.

@export var destino: Marker2D


func interactuar() -> bool:
	if destino == null:
		return false
	BusEventos.traslado_solicitado.emit(destino.global_position)
	return true
