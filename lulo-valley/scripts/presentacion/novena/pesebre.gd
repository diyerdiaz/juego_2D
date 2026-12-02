class_name Pesebre
extends StaticBody2D
## Pesebre con colisión en la base y una estrella que titila (con su luz cálida).

const SEMIPERIODO: float = 0.7
const ALFA_MINIMO: float = 0.45
const ESCALA_MINIMA: float = 0.9
const ESCALA_MAXIMA: float = 1.15
const ENERGIA_MINIMA: float = 0.5
const ENERGIA_MAXIMA: float = 1.0

var _titileo: Tween = null

@onready var _estrella: Sprite2D = $Estrella
@onready var _luz: PointLight2D = $Luz


func _ready() -> void:
	_titileo = create_tween().set_loops()
	_titileo.tween_method(_brillar, 0.0, 1.0, SEMIPERIODO).set_trans(Tween.TRANS_SINE)
	_titileo.tween_method(_brillar, 1.0, 0.0, SEMIPERIODO).set_trans(Tween.TRANS_SINE)


func esta_titilando() -> bool:
	return _titileo != null and _titileo.is_running()


func pausar_titileo() -> void:
	if _titileo != null:
		_titileo.pause()


func reanudar_titileo() -> void:
	if _titileo != null:
		_titileo.play()


func _brillar(intensidad: float) -> void:
	_estrella.modulate.a = lerpf(ALFA_MINIMO, 1.0, intensidad)
	_estrella.scale = Vector2.ONE * lerpf(ESCALA_MINIMA, ESCALA_MAXIMA, intensidad)
	_luz.energy = lerpf(ENERGIA_MINIMA, ENERGIA_MAXIMA, intensidad)
