extends Node2D
## Conecta el jugador con el HUD mediante señales.

@onready var _jugador: Jugador = $Jugador
@onready var _hud: Hud = $HUD


func _ready() -> void:
	_jugador.herramienta_cambiada.connect(_hud.mostrar_herramienta)
	_hud.mostrar_herramienta(_jugador.herramienta_actual())
