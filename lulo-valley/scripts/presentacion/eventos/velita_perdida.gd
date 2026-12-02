class_name VelitaPerdida
extends Area2D
## Velita encendida que se perdió por la granja: brilla y titila para verse de noche. El
## jugador la recoge con E (interactuable) o con solo pasarle cerca, y la lleva a los elfos.

signal recogida(velita: VelitaPerdida)

const GRUPO_INTERACTUABLES: StringName = &"interactuables"
const SEMIPERIODO_TITILEO: float = 0.35
const ENERGIA_MINIMA: float = 0.9
const ENERGIA_MAXIMA: float = 1.4
const CUADRO_LLAMA_A: int = 1
const CUADRO_LLAMA_B: int = 2
const UMBRAL_CAMBIO_DE_CUADRO: float = 0.5

@export_range(0, 3) var color_indice: int = 0:
	set = _poner_color

var _recogida: bool = false
var _titileo: Tween = null

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _luz: PointLight2D = $Luz


func _ready() -> void:
	_luz.visible = true
	_luz.color = Velita.COLORES_DE_LUZ[color_indice]
	_titilar(0.0)
	_titileo = create_tween().set_loops()
	_titileo.tween_method(_titilar, 0.0, 1.0, SEMIPERIODO_TITILEO)
	_titileo.tween_method(_titilar, 1.0, 0.0, SEMIPERIODO_TITILEO)
	body_entered.connect(_al_tocarla)


func esta_recogida() -> bool:
	return _recogida


func esta_titilando() -> bool:
	return _titileo != null and _titileo.is_running()


## El jugador la recoge: deja de estar en el mapa y avisa hacia arriba.
func interactuar() -> bool:
	if _recogida:
		return false
	_recogida = true
	remove_from_group(GRUPO_INTERACTUABLES)
	collision_layer = 0
	recogida.emit(self)
	queue_free()
	return true


## Solo la máscara de colisión (capa del jugador) deja entrar cuerpos aquí.
func _al_tocarla(_cuerpo: Node2D) -> void:
	interactuar()


func _poner_color(valor: int) -> void:
	color_indice = clampi(valor, 0, Velita.CANTIDAD_COLORES - 1)
	if is_node_ready():
		_luz.color = Velita.COLORES_DE_LUZ[color_indice]
		_titilar(0.0)


func _titilar(intensidad: float) -> void:
	_luz.energy = lerpf(ENERGIA_MINIMA, ENERGIA_MAXIMA, intensidad)
	var llama: int = CUADRO_LLAMA_B if intensidad > UMBRAL_CAMBIO_DE_CUADRO else CUADRO_LLAMA_A
	_sprite.frame = color_indice * Velita.CUADROS_POR_COLOR + llama
