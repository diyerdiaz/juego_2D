class_name TramoCerca
extends RefCounted
## Un tramo de cerca: dónde va y cómo se orienta el sprite.
## La esquina base del sprite es la superior izquierda.

enum Tipo { HORIZONTAL, VERTICAL, ESQUINA }

var baldosa: Vector2i
var tipo: Tipo
var voltear_h: bool
var voltear_v: bool


func _init(
	p_baldosa: Vector2i, p_tipo: Tipo, p_voltear_h: bool = false, p_voltear_v: bool = false
) -> void:
	baldosa = p_baldosa
	tipo = p_tipo
	voltear_h = p_voltear_h
	voltear_v = p_voltear_v
