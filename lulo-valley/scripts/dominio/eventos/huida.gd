class_name Huida
extends RefCounted
## Geometría de la huida de un Gruñón, sin nodos: se aleja de la amenaza esquivando un poco,
## desliza junto a las paredes de su zona y, si queda acorralado, corre hacia el centro.

## Si al pegarse a una pared queda menos movimiento que esto, se prefiere ir al centro.
const MOVIMIENTO_MINIMO: float = 0.35


## Dirección unitaria de huida. `desvio` (radianes) tuerce la línea recta para esquivar.
static func direccion(
	posicion: Vector2, amenaza: Vector2, zona: Rect2, margen: float, desvio: float
) -> Vector2:
	var lejos: Vector2 = posicion - amenaza
	if lejos.is_zero_approx():
		lejos = Vector2.RIGHT
	var deseada: Vector2 = lejos.normalized().rotated(desvio)
	var libre: Vector2 = _sin_empujar_paredes(deseada, posicion, zona, margen)
	if libre.length() < MOVIMIENTO_MINIMO:
		return (zona.get_center() - posicion).normalized()
	return libre.normalized()


static func limitar(posicion: Vector2, zona: Rect2) -> Vector2:
	return Vector2(
		clampf(posicion.x, zona.position.x, zona.end.x),
		clampf(posicion.y, zona.position.y, zona.end.y)
	)


static func punto_en(zona: Rect2, margen: float, azar: RandomNumberGenerator) -> Vector2:
	var interior: Rect2 = zona.grow(-margen)
	return Vector2(
		azar.randf_range(interior.position.x, interior.end.x),
		azar.randf_range(interior.position.y, interior.end.y)
	)


static func _sin_empujar_paredes(
	direccion_deseada: Vector2, posicion: Vector2, zona: Rect2, margen: float
) -> Vector2:
	var libre: Vector2 = direccion_deseada
	if _empuja_contra(posicion.x, direccion_deseada.x, zona.position.x, zona.end.x, margen):
		libre.x = 0.0
	if _empuja_contra(posicion.y, direccion_deseada.y, zona.position.y, zona.end.y, margen):
		libre.y = 0.0
	return libre


static func _empuja_contra(
	valor: float, empuje: float, minimo: float, maximo: float, margen: float
) -> bool:
	return (
		(valor <= minimo + margen and empuje < 0.0) or (valor >= maximo - margen and empuje > 0.0)
	)
