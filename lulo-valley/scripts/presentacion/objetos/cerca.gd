class_name Cerca
extends StaticBody2D
## Un tramo de cerca de una baldosa. Elige su sprite y orientación según el tramo.

@export var textura_horizontal: Texture2D
@export var textura_vertical: Texture2D
@export var textura_esquina: Texture2D

@onready var _sprite: Sprite2D = $Sprite2D


func configurar(tramo: TramoCerca) -> void:
	_sprite.texture = _textura_de(tramo.tipo)
	_sprite.flip_h = tramo.voltear_h
	_sprite.flip_v = tramo.voltear_v


func _textura_de(tipo: TramoCerca.Tipo) -> Texture2D:
	match tipo:
		TramoCerca.Tipo.VERTICAL:
			return textura_vertical
		TramoCerca.Tipo.ESQUINA:
			return textura_esquina
		_:
			return textura_horizontal
