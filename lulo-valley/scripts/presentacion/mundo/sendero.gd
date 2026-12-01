class_name Sendero
extends Node2D
## Camino de tierra formado por rectángulos de baldosas. Los bosques lo dejan libre.

@export var tramos: Array[Rect2i] = []
@export var textura: Texture2D


func _draw() -> void:
	if textura == null:
		return
	for baldosa: Vector2i in baldosas():
		draw_texture(textura, Vector2(baldosa * MedidasMundo.LADO_BALDOSA))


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
