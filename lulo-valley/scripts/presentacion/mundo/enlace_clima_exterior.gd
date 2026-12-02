class_name EnlaceClimaExterior
extends Node
## Hace que el clima solo se vea mientras el jugador está en el mapa: dentro de la casa no caen
## bolas ni hilos de viento. Escucha a LimitesCamara, que ya sabe si el jugador está fuera.

@export var limites: LimitesCamara
@export var clima: ClimaNavidad


func _ready() -> void:
	limites.entorno_cambiado.connect(clima.mostrar_precipitacion)
	clima.mostrar_precipitacion(limites.dentro_del_mapa())
