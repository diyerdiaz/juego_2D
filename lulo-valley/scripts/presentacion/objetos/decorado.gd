class_name Decorado
extends StaticBody2D
## Árbol, arbusto o roca. Su origen está a la altura de la base, para ordenar por profundidad.

@export var texturas: Array[Texture2D] = []

@onready var _sprite: Sprite2D = $Sprite2D


func aplicar_variante(indice: int) -> void:
	if not texturas.is_empty():
		_sprite.texture = texturas[indice % texturas.size()]
