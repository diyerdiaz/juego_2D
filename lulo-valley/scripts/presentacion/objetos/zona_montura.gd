class_name ZonaMontura
extends Area2D
## Zona interactuable del caballo: al interactuar entrega al jugador cercano a `accion`.
## El jugador la encuentra por el grupo "interactuables" como a la cama o la puerta.

var accion: Callable = Callable()


func interactuar() -> bool:
	var candidato: Jugador = _jugador_cercano()
	if candidato == null or not accion.is_valid():
		return false
	return accion.call(candidato) as bool


func _jugador_cercano() -> Jugador:
	for cuerpo in get_overlapping_bodies():
		if cuerpo is Jugador and not (cuerpo as Jugador).esta_entregado():
			return cuerpo as Jugador
	return null
