class_name Cama
extends Area2D
## Cama interactuable: al usarla pide dormir por el bus. No conoce al jugador ni al calendario.


func interactuar() -> bool:
	BusEventos.dormir_solicitado.emit()
	return true
