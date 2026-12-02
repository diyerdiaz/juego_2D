class_name InterruptorTemporada
extends Node
## Muestra u oculta un elemento navideño según la temporada. Fuera de temporada el objetivo
## queda invisible, sin procesar y, si es un cuerpo físico (o contiene alguno), sin colisión.
## Con `invertido` hace lo contrario (lo oculta en temporada: p. ej. el cultivo bajo el camino).
## Reevalúa la temporada cada `intervalo_reevaluacion` segundos para sesiones largas y cuando
## alguien llama a `aplicar` sobre el grupo `estacionales` (vista previa de eventos).

signal temporada_aplicada(activa: bool)

const INTERVALO_REEVALUACION_POR_DEFECTO: float = 60.0
const GRUPO: StringName = &"estacionales"

@export var objetivo: Node2D
@export var invertido: bool = false
@export var intervalo_reevaluacion: float = INTERVALO_REEVALUACION_POR_DEFECTO

var _modo_original: Node.ProcessMode = Node.PROCESS_MODE_INHERIT
var _capas_originales: Dictionary = {}
var _guardado: bool = false


func _ready() -> void:
	add_to_group(GRUPO)
	aplicar()
	var temporizador := Timer.new()
	temporizador.wait_time = intervalo_reevaluacion
	temporizador.autostart = true
	temporizador.process_mode = Node.PROCESS_MODE_ALWAYS
	temporizador.timeout.connect(aplicar)
	add_child(temporizador)


func aplicar() -> void:
	_guardar_estado_original()
	var activa: bool = TemporadaNavidad.esta_activa() != invertido
	objetivo.visible = activa
	objetivo.process_mode = _modo_original if activa else Node.PROCESS_MODE_DISABLED
	for cuerpo: CollisionObject2D in _capas_originales:
		if is_instance_valid(cuerpo):
			cuerpo.collision_layer = _capas_originales[cuerpo] if activa else 0
	temporada_aplicada.emit(activa)


func _guardar_estado_original() -> void:
	if _guardado:
		return
	_guardado = true
	_modo_original = objetivo.process_mode
	for nodo: Node in [objetivo] + objetivo.find_children("*", "CollisionObject2D", true, false):
		var cuerpo := nodo as CollisionObject2D
		if cuerpo != null:
			_capas_originales[cuerpo] = cuerpo.collision_layer
