class_name ZonaEntrega
extends Area2D
## Zona a la que el jugador habla con E para entregar o recoger algo (velitas junto a los elfos,
## cervezas en la mesa o con los elfos). Delega en quien la configure (el evento) y devuelve si
## se hizo algo.

const GRUPO_INTERACTUABLES: StringName = &"interactuables"

var _atencion: Callable = Callable()


## `atencion` es un `func() -> bool`: true si hizo algo o mostró un aviso.
func configurar(atencion: Callable) -> void:
	_atencion = atencion


func interactuar() -> bool:
	if _atencion.is_null():
		return false
	return _atencion.call() as bool


## Deja de aceptar interacciones (el evento está terminando o ya no queda nada).
func desactivar() -> void:
	remove_from_group(GRUPO_INTERACTUABLES)
	collision_layer = 0
	_atencion = Callable()
