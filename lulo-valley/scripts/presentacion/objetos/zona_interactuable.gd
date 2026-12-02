class_name ZonaInteractuable
extends Area2D
## Zona genérica a la que se le puede hablar con E. No conoce al jugador: avisa con una señal.

signal interactuada


func interactuar() -> bool:
	interactuada.emit()
	return true
