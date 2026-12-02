class_name Sendero
extends Node2D
## Camino de tierra formado por rectángulos de baldosas. Los bosques lo dejan libre.
## Si hay `textura_borde` (un borde pegado al lado superior de la baldosa), se dibuja en cada
## lado de baldosa que no limita con otra del camino; se usa, por ejemplo, para la nieve.

const LADOS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

@export var tramos: Array[Rect2i] = []
@export var textura: Texture2D:
	set(valor):
		textura = valor
		queue_redraw()
@export var textura_borde: Texture2D:
	set(valor):
		textura_borde = valor
		queue_redraw()


func _draw() -> void:
	if textura == null:
		return
	var lado: int = MedidasMundo.LADO_BALDOSA
	for baldosa: Vector2i in baldosas():
		draw_texture(textura, Vector2(baldosa * lado))
	if dibuja_bordes():
		_dibujar_bordes()
	draw_set_transform(Vector2.ZERO)


func baldosas() -> Array[Vector2i]:
	var unicas: Dictionary = {}
	for tramo: Rect2i in tramos:
		for y in range(tramo.position.y, tramo.end.y):
			for x in range(tramo.position.x, tramo.end.x):
				unicas[Vector2i(x, y)] = true
	var resultado: Array[Vector2i] = []
	resultado.assign(unicas.keys())
	return resultado


func contiene(baldosa: Vector2i) -> bool:
	for tramo: Rect2i in tramos:
		if tramo.has_point(baldosa):
			return true
	return false


func dibuja_bordes() -> bool:
	return textura_borde != null


## Direcciones (UP, RIGHT, DOWN, LEFT) en las que la baldosa no tiene otra del camino al lado.
func lados_expuestos(baldosa: Vector2i) -> Array[Vector2i]:
	var expuestos: Array[Vector2i] = []
	for direccion: Vector2i in LADOS:
		if not contiene(baldosa + direccion):
			expuestos.append(direccion)
	return expuestos


func _dibujar_bordes() -> void:
	var lado: int = MedidasMundo.LADO_BALDOSA
	var mitad: Vector2 = Vector2.ONE * (lado / 2.0)
	for baldosa: Vector2i in baldosas():
		for direccion: Vector2i in lados_expuestos(baldosa):
			var giro: float = Vector2.UP.angle_to(Vector2(direccion))
			draw_set_transform(MedidasMundo.centro_de(baldosa), giro)
			draw_texture(textura_borde, -mitad)
