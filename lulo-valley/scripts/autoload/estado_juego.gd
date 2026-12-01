extends Node
## Estado global de la partida. Por ahora solo guarda el inventario del jugador.

const CULTIVO_INICIAL: DatosCultivo = preload("res://datos/cultivos/lulo.tres")
const SEMILLAS_INICIALES: int = 10

var inventario: Inventario


func _init() -> void:
	nueva_partida()


func nueva_partida() -> void:
	inventario = Inventario.new()
	inventario.agregar(CULTIVO_INICIAL.item_semilla, SEMILLAS_INICIALES)
