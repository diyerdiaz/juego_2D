extends Node
## Estado global de la partida: inventario del jugador y calendario.

const CULTIVO_INICIAL: DatosCultivo = preload("res://datos/cultivos/lulo.tres")
const ABONO: DatosAbono = preload("res://datos/items/abono.tres")
const SEMILLAS_INICIALES: int = 10
const ABONOS_INICIALES: int = 5

var inventario: Inventario
var calendario: Calendario


func _init() -> void:
	nueva_partida()


func nueva_partida() -> void:
	inventario = Inventario.new()
	inventario.agregar(CULTIVO_INICIAL.item_semilla, SEMILLAS_INICIALES)
	inventario.agregar(ABONO, ABONOS_INICIALES)
	_desconectar_calendario()
	calendario = Calendario.new()
	calendario.dia_terminado.connect(_anunciar_dia_nuevo)
	calendario.hora_limite_alcanzada.connect(_pedir_dormir)


func _anunciar_dia_nuevo(_dia_que_termina: int) -> void:
	BusEventos.dia_cambiado.emit()


func _pedir_dormir() -> void:
	BusEventos.dormir_solicitado.emit()


func _desconectar_calendario() -> void:
	if calendario == null:
		return
	calendario.dia_terminado.disconnect(_anunciar_dia_nuevo)
	calendario.hora_limite_alcanzada.disconnect(_pedir_dormir)
