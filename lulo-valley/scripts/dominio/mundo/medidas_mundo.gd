class_name MedidasMundo
extends RefCounted
## Conversión entre baldosas de la rejilla del mundo y píxeles.

const LADO_BALDOSA: int = 32


static func centro_de(baldosa: Vector2i) -> Vector2:
	return Vector2(baldosa * LADO_BALDOSA) + Vector2.ONE * (LADO_BALDOSA / 2.0)


static func a_pixeles(area: Rect2i) -> Rect2i:
	return Rect2i(area.position * LADO_BALDOSA, area.size * LADO_BALDOSA)
