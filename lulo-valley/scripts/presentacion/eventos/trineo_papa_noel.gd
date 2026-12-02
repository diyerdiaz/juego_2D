class_name TrineoPapaNoel
extends Node2D
## Papá Noel en su trineo tirado por renos: llega volando, aterriza, habla con un globo y se
## va volando. El nodo vuela con un leve vaivén; en tierra se queda quieto.
## El sprite está dibujado mirando a la IZQUIERDA (renos delante, a la izquierda); al volar hacia
## la derecha se voltea para que los renos sigan yendo delante, en la dirección del vuelo.

signal aterrizado
signal se_fue

const AMPLITUD_VAIVEN: float = 3.0
const SEMIPERIODO_VAIVEN: float = 0.45

@export var escena_globo: PackedScene

var _en_tierra: bool = false
var _globo: GloboDialogo = null
var _vuelo: Tween = null
var _vaiven: Tween = null
var _velocidad: float = 1.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _punto_globo: Marker2D = $PuntoGlobo


func _ready() -> void:
	_iniciar_vaiven()


func esta_en_tierra() -> bool:
	return _en_tierra


func mira_a_la_derecha() -> bool:
	return _sprite.flip_h


func acelerar(factor: float) -> void:
	_velocidad *= factor


func aterrizar(destino: Vector2, duracion: float) -> void:
	_volar_a(destino, duracion, Tween.EASE_OUT)
	_vuelo.tween_callback(_al_aterrizar)


func despegar(destino: Vector2, duracion: float) -> void:
	_en_tierra = false
	_iniciar_vaiven()
	_volar_a(destino, duracion, Tween.EASE_IN)
	_vuelo.tween_callback(se_fue.emit)


func decir(frase: String, duracion: float) -> GloboDialogo:
	if is_instance_valid(_globo):
		_globo.queue_free()
	_globo = escena_globo.instantiate() as GloboDialogo
	add_child(_globo)
	_globo.position = _punto_globo.position
	_globo.mostrar(frase, duracion)
	return _globo


func globo_actual() -> GloboDialogo:
	return _globo if is_instance_valid(_globo) else null


func _volar_a(destino: Vector2, duracion: float, suavizado: Tween.EaseType) -> void:
	_mirar_hacia(destino.x - position.x)
	if _vuelo != null:
		_vuelo.kill()
	_vuelo = create_tween().set_trans(Tween.TRANS_SINE).set_ease(suavizado)
	_vuelo.set_speed_scale(_velocidad)
	_vuelo.tween_property(self, "position", destino, duracion)


func _mirar_hacia(avance_x: float) -> void:
	if is_zero_approx(avance_x):
		return
	var a_la_derecha: bool = avance_x > 0.0
	_sprite.flip_h = a_la_derecha
	var lado: float = -1.0 if a_la_derecha else 1.0
	_punto_globo.position.x = absf(_punto_globo.position.x) * lado


func _al_aterrizar() -> void:
	_en_tierra = true
	_vaiven.kill()
	_sprite.position.y = _posicion_base_y()
	aterrizado.emit()


func _iniciar_vaiven() -> void:
	var base: float = _posicion_base_y()
	if _vaiven != null:
		_vaiven.kill()
	_vaiven = create_tween().set_loops()
	_vaiven.tween_property(_sprite, "position:y", base - AMPLITUD_VAIVEN, SEMIPERIODO_VAIVEN)
	_vaiven.tween_property(_sprite, "position:y", base + AMPLITUD_VAIVEN, SEMIPERIODO_VAIVEN)


func _posicion_base_y() -> float:
	return -float(_sprite.texture.get_height()) / 2.0
