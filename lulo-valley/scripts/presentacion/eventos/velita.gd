class_name Velita
extends Area2D
## Velita del Día de las velitas: nace apagada y se enciende con E (o por un elfo). Encendida,
## su llama titila y su luz cálida parpadea. Una velita encendida deja de ser interactuable.

signal encendida(velita: Velita)

const GRUPO_INTERACTUABLES: StringName = &"interactuables"
const CUADROS_POR_COLOR: int = 3
const CANTIDAD_COLORES: int = 4
const SEMIPERIODO_TITILEO: float = 0.18
const ENERGIA_MINIMA: float = 0.55
const ENERGIA_MAXIMA: float = 0.95
const UMBRAL_CAMBIO_DE_CUADRO: float = 0.5
const COLORES_DE_LUZ: Array[Color] = [
	Color("ff9a6a"), Color("ffe08a"), Color("ffc890"), Color("ffe69a")
]

@export_range(0, 3) var color_indice: int = 0:
	set = _poner_color

var _encendida: bool = false
var _titileo: Tween = null

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _luz: PointLight2D = $Luz


func _ready() -> void:
	_luz.visible = false
	_mostrar_cuadro(0)


func esta_encendida() -> bool:
	return _encendida


func esta_titilando() -> bool:
	return _titileo != null and _titileo.is_running()


func interactuar() -> bool:
	return encender()


## Prende la llama. Devuelve false si ya estaba encendida.
func encender() -> bool:
	if _encendida:
		return false
	_encendida = true
	remove_from_group(GRUPO_INTERACTUABLES)
	collision_layer = 0
	_luz.visible = true
	_iniciar_titileo()
	encendida.emit(self)
	return true


func _poner_color(valor: int) -> void:
	color_indice = clampi(valor, 0, CANTIDAD_COLORES - 1)
	if is_node_ready():
		_luz.color = COLORES_DE_LUZ[color_indice]
		_mostrar_cuadro(1 if _encendida else 0)


func _mostrar_cuadro(llama: int) -> void:
	_sprite.frame = color_indice * CUADROS_POR_COLOR + llama
	_luz.color = COLORES_DE_LUZ[color_indice]


func _iniciar_titileo() -> void:
	_titilar(0.0)
	_titileo = create_tween().set_loops()
	_titileo.tween_method(_titilar, 0.0, 1.0, SEMIPERIODO_TITILEO)
	_titileo.tween_method(_titilar, 1.0, 0.0, SEMIPERIODO_TITILEO)


func _titilar(intensidad: float) -> void:
	_luz.energy = lerpf(ENERGIA_MINIMA, ENERGIA_MAXIMA, intensidad)
	_mostrar_cuadro(2 if intensidad > UMBRAL_CAMBIO_DE_CUADRO else 1)
