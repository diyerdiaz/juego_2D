class_name TextoFlotante
extends Node2D
## Aviso breve que sube y se desvanece, y luego se elimina solo.

const DISTANCIA_DE_SUBIDA: float = 16.0

@export var duracion: float = 1.0

@onready var _etiqueta: Label = $Etiqueta


func mostrar(texto_a_mostrar: String) -> void:
	_etiqueta.text = texto_a_mostrar
	var tween: Tween = create_tween().set_parallel(true)
	tween.tween_property(self, "position:y", position.y - DISTANCIA_DE_SUBIDA, duracion)
	tween.tween_property(self, "modulate:a", 0.0, duracion)
	tween.chain().tween_callback(queue_free)


func texto() -> String:
	return _etiqueta.text
