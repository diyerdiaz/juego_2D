class_name ZonaEntregaVelitas
extends Area2D
## Zona junto a los elfos donde el jugador entrega las velitas con E. Delega en quien la
## configure (el evento) y devuelve si se hizo algo.

const GRUPO_INTERACTUABLES: StringName = &"interactuables"

var _atencion: Callable = Callable()


## `atencion` es un `func() -> bool`: true si entregó algo o mostró un aviso.
func configurar(atencion: Callable) -> void:
	_atencion = atencion


func interactuar() -> bool:
	if _atencion.is_null():
		return false
	return _atencion.call() as bool


## Deja de aceptar entregas (el evento está terminando).
func desactivar() -> void:
	remove_from_group(GRUPO_INTERACTUABLES)
	collision_layer = 0
	_atencion = Callable()
