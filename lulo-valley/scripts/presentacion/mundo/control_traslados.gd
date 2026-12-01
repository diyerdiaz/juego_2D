class_name ControlTraslados
extends Node
## Mueve al jugador al destino de un traslado, con fundido, sin cambiar de escena
## (así el estado de las parcelas se conserva). Debe ir después de la transición.

@export var jugador: Jugador
@export var transicion: TransicionDormir
@export var camara: Camera2D


func _ready() -> void:
	BusEventos.traslado_solicitado.connect(_trasladar)


func _trasladar(destino: Vector2) -> void:
	transicion.ejecutar(_mover.bind(destino), false)


func _mover(destino: Vector2) -> void:
	jugador.global_position = destino
	if camara != null:
		camara.reset_smoothing()
