class_name MunecoNavidad
extends StaticBody2D
## Muñeco decorativo con animación idle de tres cuadros: de nieve o Papá Noel.

enum Variante { NIEVE, PAPA_NOEL }

const ANIMACIONES: Dictionary = {
	Variante.NIEVE: &"nieve",
	Variante.PAPA_NOEL: &"papa_noel",
}

@export var variante: Variante = Variante.NIEVE:
	set(valor):
		variante = valor
		_aplicar_variante()

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	_aplicar_variante()
	var cuadros: int = _sprite.sprite_frames.get_frame_count(_sprite.animation)
	_sprite.set_frame_and_progress(randi() % cuadros, randf())


func _aplicar_variante() -> void:
	if is_node_ready():
		_sprite.play(ANIMACIONES[variante] as StringName)
