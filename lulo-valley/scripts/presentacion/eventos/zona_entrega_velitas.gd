class_name ZonaEntregaVelitas
extends Area2D
## Zona junto a los elfos donde el jugador entrega las velitas con E. Solo avisa hacia arriba.

signal entrega_pedida

const GRUPO_INTERACTUABLES: StringName = &"interactuables"


func interactuar() -> bool:
	entrega_pedida.emit()
	return true


## Deja de aceptar entregas (el evento está terminando).
func desactivar() -> void:
	remove_from_group(GRUPO_INTERACTUABLES)
	collision_layer = 0
