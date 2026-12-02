class_name InterruptorTemporada
extends Node
## Muestra u oculta un elemento navideño según la temporada. Fuera de temporada el objetivo
## queda invisible, sin procesar y, si es un cuerpo físico, sin colisión.

signal temporada_aplicada(activa: bool)

@export var objetivo: Node2D

var _modo_original: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var _capa_original: int = 0
var _guardado: bool = false


func _ready() -> void:
	aplicar()


func aplicar() -> void:
	_guardar_estado_original()
	var activa: bool = TemporadaNavidad.esta_activa()
	objetivo.visible = activa
	objetivo.process_mode = _modo_original if activa else Node.PROCESS_MODE_DISABLED
	var cuerpo := objetivo as CollisionObject2D
	if cuerpo != null:
		cuerpo.collision_layer = _capa_original if activa else 0
	temporada_aplicada.emit(activa)


func _guardar_estado_original() -> void:
	if _guardado:
		return
	_guardado = true
	_modo_original = objetivo.process_mode
	var cuerpo := objetivo as CollisionObject2D
	if cuerpo != null:
		_capa_original = cuerpo.collision_layer
