class_name LimitesCamara
extends Node
## Limita la cámara al mapa mientras el jugador está en él. En el interior de la casa (fuera del
## mapa) libera los límites para que la cámara siga al jugador sin recortes.

signal entorno_cambiado(en_mapa: bool)

const SIN_LIMITE: int = 10000000

@export var jugador: Jugador
@export var camara: Camera2D
@export var limites: Rect2i

var _dentro: bool = false
var _inicializado: bool = false


func _ready() -> void:
	_actualizar()


func _process(_delta: float) -> void:
	_actualizar()


func dentro_del_mapa() -> bool:
	return _dentro


func _actualizar() -> void:
	var dentro: bool = limites.has_point(Vector2i(jugador.global_position))
	if _inicializado and dentro == _dentro:
		return
	_inicializado = true
	_dentro = dentro
	entorno_cambiado.emit(dentro)
	var activos: Rect2i = limites if dentro else _sin_limites()
	camara.limit_left = activos.position.x
	camara.limit_top = activos.position.y
	camara.limit_right = activos.end.x
	camara.limit_bottom = activos.end.y


func _sin_limites() -> Rect2i:
	return Rect2i(-SIN_LIMITE, -SIN_LIMITE, 2 * SIN_LIMITE, 2 * SIN_LIMITE)
