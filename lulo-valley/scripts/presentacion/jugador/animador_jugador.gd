class_name AnimadorJugador
extends Node
## Elige la animación del jugador observando su velocidad, hacia dónde mira y la señal
## `herramienta_usada`. El jugador no sabe nada de animaciones: solo ofrece
## `movimiento_bloqueado`, que este nodo activa mientras dura `usar_<dir>`.

const UMBRAL_MOVIMIENTO: float = 1.0
const ESTADO_QUIETO: StringName = &"quieto"
const ESTADO_CAMINAR: StringName = &"caminar"
const ESTADO_USAR: StringName = &"usar"

@export var jugador: Jugador
@export var sprite: AnimatedSprite2D

var _usando: bool = false


static func nombre_animacion(estado: StringName, direccion: Vector2) -> StringName:
	return StringName("%s_%s" % [estado, _nombre_direccion(direccion)])


static func _nombre_direccion(direccion: Vector2) -> String:
	if absf(direccion.x) > absf(direccion.y):
		return "derecha" if direccion.x > 0.0 else "izquierda"
	return "abajo" if direccion.y > 0.0 else "arriba"


func _ready() -> void:
	jugador.herramienta_usada.connect(_al_usar_herramienta)
	sprite.animation_finished.connect(_al_terminar_animacion)


func _physics_process(_delta: float) -> void:
	if _usando:
		return
	var moviendose: bool = jugador.velocity.length() > UMBRAL_MOVIMIENTO
	var estado: StringName = ESTADO_CAMINAR if moviendose else ESTADO_QUIETO
	_reproducir(nombre_animacion(estado, jugador.direccion_mirada))


func _al_usar_herramienta(direccion: Vector2) -> void:
	var animacion: StringName = nombre_animacion(ESTADO_USAR, direccion)
	if not sprite.sprite_frames.has_animation(animacion):
		return
	_usando = true
	jugador.movimiento_bloqueado = true
	sprite.play(animacion)


func _al_terminar_animacion() -> void:
	if not _usando:
		return
	_usando = false
	jugador.movimiento_bloqueado = false


func _reproducir(animacion: StringName) -> void:
	if sprite.animation != animacion or not sprite.is_playing():
		sprite.play(animacion)
