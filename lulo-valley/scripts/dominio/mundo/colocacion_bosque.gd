class_name ColocacionBosque
extends RefCounted
## Un elemento del bosque (árbol, arbusto o roca) situado en una baldosa.

enum Tipo { ARBOL, ARBUSTO, ROCA }

var tipo: Tipo
var baldosa: Vector2i
var variante: int


func _init(p_tipo: Tipo, p_baldosa: Vector2i, p_variante: int = 0) -> void:
	tipo = p_tipo
	baldosa = p_baldosa
	variante = p_variante
