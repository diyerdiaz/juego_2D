class_name Elfo
extends Node2D
## Elfo navideño: ejecuta acciones (rezar, cantar...) como animaciones y habla con globos.
## Cada variante tiene su propia ropa y gorro para que no se vean todos iguales.

@export var variantes: Array[SpriteFrames] = []
@export var escena_globo: PackedScene
@export var variante: int = 0:
	set = _poner_variante

var _globo: GloboDialogo = null

@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var _punto_globo: Marker2D = $PuntoGlobo


func _ready() -> void:
	_poner_variante(variante)
	_mostrar_variante()
	_sprite.play(&"quieto")


func cantidad_variantes() -> int:
	return variantes.size()


func actuar(accion: StringName) -> bool:
	if not _sprite.sprite_frames.has_animation(accion):
		return false
	_sprite.play(accion)
	var cuadros: int = _sprite.sprite_frames.get_frame_count(accion)
	_sprite.set_frame_and_progress(variante % cuadros, 0.0)
	return true


## Mira a la izquierda o a la derecha sin voltear el globo (solo gira el dibujo).
func voltear(hacia_la_izquierda: bool) -> void:
	_sprite.flip_h = hacia_la_izquierda


func cerrar_globo() -> void:
	var actual: GloboDialogo = globo_actual()
	if actual != null:
		actual.queue_free()
	_globo = null


func animacion() -> StringName:
	return _sprite.animation


func decir(frase: String, duracion: float) -> GloboDialogo:
	if frase.is_empty():
		return null
	var anterior: GloboDialogo = globo_actual()
	if anterior != null:
		anterior.queue_free()
	_globo = escena_globo.instantiate() as GloboDialogo
	add_child(_globo)
	_globo.position = _punto_globo.position
	_globo.mostrar(frase, duracion)
	return _globo


func globo_actual() -> GloboDialogo:
	return _globo if is_instance_valid(_globo) else null


func _poner_variante(valor: int) -> void:
	variante = valor if variantes.is_empty() else clampi(valor, 0, variantes.size() - 1)
	if is_node_ready():
		_mostrar_variante()


func _mostrar_variante() -> void:
	var actual: StringName = _sprite.animation
	_sprite.sprite_frames = variantes[variante]
	if _sprite.sprite_frames.has_animation(actual):
		_sprite.play(actual)
