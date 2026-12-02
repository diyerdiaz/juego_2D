class_name BordesMapa
extends StaticBody2D
## Cuatro paredes invisibles justo fuera del borde de `area` para que nadie salga del mapa.

const GROSOR: float = 64.0
const CAPA_MUROS: int = 1

@export var area: Rect2 = Rect2()


func _ready() -> void:
	collision_layer = 0
	set_collision_layer_value(CAPA_MUROS, true)
	collision_mask = 0
	for pared: Rect2 in _paredes():
		_agregar_pared(pared)


func _paredes() -> Array[Rect2]:
	var ancho: float = area.size.x + 2.0 * GROSOR
	var norte := Rect2(area.position.x - GROSOR, area.position.y - GROSOR, ancho, GROSOR)
	var sur := Rect2(area.position.x - GROSOR, area.end.y, ancho, GROSOR)
	var oeste := Rect2(area.position.x - GROSOR, area.position.y, GROSOR, area.size.y)
	var este := Rect2(area.end.x, area.position.y, GROSOR, area.size.y)
	return [norte, sur, oeste, este]


func _agregar_pared(pared: Rect2) -> void:
	var forma := RectangleShape2D.new()
	forma.size = pared.size
	var colision := CollisionShape2D.new()
	colision.shape = forma
	colision.position = pared.get_center()
	add_child(colision)
