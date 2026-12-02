class_name ZonaNovena
extends Area2D
## Zona interactuable de la novena. No conoce al jugador: avisa con una señal a quien la escuche.

signal interactuada


func interactuar() -> bool:
	interactuada.emit()
	return true
