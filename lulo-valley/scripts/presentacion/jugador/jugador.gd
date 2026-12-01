class_name Jugador
extends CharacterBody2D
## Movimiento y orientación. El uso de herramientas lo delega a ZonaInteraccion.

signal herramienta_cambiada(herramienta: Herramienta)

@export var velocidad: float = 120.0

var direccion_mirada: Vector2 = Vector2.DOWN
var control_manual: bool = true
var entrada_externa: Vector2 = Vector2.ZERO

@onready var _zona: ZonaInteraccion = $ZonaInteraccion


func _ready() -> void:
	_zona.herramienta_cambiada.connect(herramienta_cambiada.emit)
	mirar_hacia(direccion_mirada)


func _physics_process(_delta: float) -> void:
	var entrada: Vector2 = _leer_entrada()
	velocity = entrada * velocidad
	move_and_slide()
	if entrada != Vector2.ZERO:
		mirar_hacia(_eje_dominante(entrada))


func _leer_entrada() -> Vector2:
	if not control_manual:
		return entrada_externa
	return Input.get_vector("mover_izquierda", "mover_derecha", "mover_arriba", "mover_abajo")


func _unhandled_input(evento: InputEvent) -> void:
	if not control_manual:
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


func mirar_hacia(direccion: Vector2) -> void:
	direccion_mirada = direccion
	_zona.apuntar(direccion)


func configurar_selector(selector: SelectorHerramientas) -> void:
	_zona.configurar(selector)


func usar_herramienta() -> bool:
	return _zona.usar_herramienta()


func interactuar() -> bool:
	return _zona.interactuar()


func seleccionar_herramienta(indice: int) -> void:
	_zona.seleccionar(indice)


func herramienta_actual() -> Herramienta:
	return _zona.herramienta_actual()


func _seleccionar_por_tecla(evento: InputEvent) -> void:
	for indice in _zona.cantidad_herramientas():
		if evento.is_action_pressed("herramienta_%d" % (indice + 1)):
			seleccionar_herramienta(indice)


func _eje_dominante(entrada: Vector2) -> Vector2:
	if absf(entrada.x) >= absf(entrada.y):
		return Vector2(signf(entrada.x), 0.0)
	return Vector2(0.0, signf(entrada.y))
