class_name Jugador
extends CharacterBody2D
## Movimiento y orientación. El uso de herramientas lo delega a ZonaInteraccion.

signal herramienta_cambiada(herramienta: Herramienta)
signal herramienta_usada(direccion: Vector2)
signal control_recuperado

@export var velocidad: float = 120.0

var direccion_mirada: Vector2 = Vector2.DOWN
var control_manual: bool = true
var entrada_externa: Vector2 = Vector2.ZERO
## Mientras sea true el jugador no se desplaza (quien lo active debe soltarlo).
var movimiento_bloqueado: bool = false

var _entregado_a: Node2D = null
var _control_previo: bool = true

@onready var _zona: ZonaInteraccion = $ZonaInteraccion
@onready var _colision: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	_zona.herramienta_cambiada.connect(herramienta_cambiada.emit)
	mirar_hacia(direccion_mirada)


func _physics_process(_delta: float) -> void:
	if esta_entregado():
		return
	var entrada: Vector2 = _leer_entrada()
	velocity = Vector2.ZERO if movimiento_bloqueado else entrada * velocidad
	move_and_slide()
	if entrada != Vector2.ZERO and not movimiento_bloqueado:
		mirar_hacia(_eje_dominante(entrada))


func _leer_entrada() -> Vector2:
	if not control_manual:
		return entrada_externa
	return Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")


func _unhandled_input(evento: InputEvent) -> void:
	if not control_manual or _es_raton_emulado(evento):
		return
	if evento.is_action_pressed("usar_herramienta"):
		usar_herramienta()
	elif evento.is_action_pressed("interactuar"):
		interactuar()
	elif evento.is_action_pressed("herramienta_siguiente"):
		_zona.siguiente()
	elif evento.is_action_pressed("herramienta_anterior"):
		_zona.anterior()
	else:
		_seleccionar_por_tecla(evento)


## Un toque en la pantalla genera un clic emulado; solo el joystick y los botones deben actuar.
func _es_raton_emulado(evento: InputEvent) -> bool:
	return evento is InputEventMouseButton and evento.device == InputEvent.DEVICE_ID_EMULATION


func mirar_hacia(direccion: Vector2) -> void:
	direccion_mirada = direccion
	_zona.apuntar(direccion)


func configurar_selector(selector: SelectorHerramientas) -> void:
	_zona.configurar(selector)


func usar_herramienta() -> bool:
	return not _no_puede_actuar() and _anunciar(_zona.usar_herramienta())


func interactuar() -> bool:
	return not _no_puede_actuar() and _anunciar(_zona.interactuar())


func seleccionar_herramienta(indice: int) -> void:
	_zona.seleccionar(indice)


func herramienta_actual() -> Herramienta:
	return _zona.herramienta_actual()


## Cede el control a otro nodo (una montura, un vehículo...): el jugador deja de leer
## entrada, se oculta y no colisiona. Quien lo recibe es quien lo mueve.
func entregar_control(a: Node2D) -> void:
	if esta_entregado():
		return
	_entregado_a = a
	_control_previo = control_manual
	control_manual = false
	entrada_externa = Vector2.ZERO
	velocity = Vector2.ZERO
	visible = false
	_colision.set_deferred("disabled", true)


func recuperar_control(posicion: Vector2) -> void:
	if not esta_entregado():
		return
	_entregado_a = null
	control_manual = _control_previo
	global_position = posicion
	visible = true
	_colision.set_deferred("disabled", false)
	control_recuperado.emit()


func esta_entregado() -> bool:
	return _entregado_a != null


func _no_puede_actuar() -> bool:
	return movimiento_bloqueado or esta_entregado()


func _anunciar(ejecutada: bool) -> bool:
	if ejecutada:
		herramienta_usada.emit(direccion_mirada)
	return ejecutada


func _seleccionar_por_tecla(evento: InputEvent) -> void:
	for indice in _zona.cantidad_herramientas():
		if evento.is_action_pressed("herramienta_%d" % (indice + 1)):
			seleccionar_herramienta(indice)


func _eje_dominante(entrada: Vector2) -> Vector2:
	if absf(entrada.x) >= absf(entrada.y):
		return Vector2(signf(entrada.x), 0.0)
	return Vector2(0.0, signf(entrada.y))
