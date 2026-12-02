class_name CicloDia
extends Node
## Tiñe el mundo según la hora del calendario con un CanvasModulate: día, atardecer, noche y
## amanecer. Dentro de la casa usa la luz de interior. El HUD va en otras capas y no se tiñe.

@export var datos: DatosCicloDia
@export var limites: LimitesCamara

var _en_interior: bool = false

@onready var _modulador: CanvasModulate = $CanvasModulate


func _ready() -> void:
	if limites != null:
		limites.entorno_cambiado.connect(_al_cambiar_entorno)
		_en_interior = not limites.dentro_del_mapa()
	actualizar()


func _process(_delta: float) -> void:
	actualizar()


func actualizar() -> void:
	if _en_interior:
		_modulador.color = datos.color_interior
	else:
		_modulador.color = datos.color_en(EstadoJuego.calendario.minutos_del_dia)


func poner_en_interior(en_interior: bool) -> void:
	_en_interior = en_interior
	actualizar()


func _al_cambiar_entorno(en_mapa: bool) -> void:
	poner_en_interior(not en_mapa)
