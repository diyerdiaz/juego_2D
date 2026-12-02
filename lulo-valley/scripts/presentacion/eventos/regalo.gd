class_name Regalo
extends Node2D
## Regalo de Nochebuena: cada índice tiene su color. Aparece con un saltito, lo roban y vuelve
## a su sitio junto a la casa cuando el jugador lo recupera.

signal devuelto

const CANTIDAD_COLORES: int = 4
const DURACION_APARICION: float = 0.35
const DURACION_VUELTA: float = 0.6
const ESCALA_INICIAL: float = 0.2
const ALTURA_SALTO: float = 14.0

@export_range(0, 3) var indice: int = 0:
	set = _poner_indice

## Sitio del regalo junto a la casa, relativo al evento.
var posicion_casa: Vector2 = Vector2.ZERO

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_poner_indice(indice)


## Aparece con un saltito en `posicion_casa`.
func aparecer() -> void:
	position = posicion_casa
	scale = Vector2.ONE * ESCALA_INICIAL
	modulate.a = 0.0
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2.ONE, DURACION_APARICION)
	tween.tween_property(self, "modulate:a", 1.0, DURACION_APARICION)
	tween.tween_property(
		self, "position:y", posicion_casa.y - ALTURA_SALTO, DURACION_APARICION / 2.0
	)
	tween.chain().tween_property(self, "position:y", posicion_casa.y, DURACION_APARICION / 2.0)


func volver_a_la_casa() -> void:
	var tween: Tween = create_tween()
	tween.tween_property(self, "position", posicion_casa, DURACION_VUELTA)
	tween.tween_callback(devuelto.emit)


func _poner_indice(valor: int) -> void:
	indice = clampi(valor, 0, CANTIDAD_COLORES - 1)
	if is_node_ready():
		_sprite.frame = indice
