class_name DemoCalendario
extends DemoAgricultura
## Demostración guionizada del calendario: el reloj corre, el jugador entra a la casa,
## duerme en la cama, sale y la planta ya creció. Hereda las piezas de la demo de agricultura.

const PUNTO_PUERTA: Vector2 = Vector2(-112, -8)
const PUNTO_CAMA: Vector2 = Vector2(-30, -16)
const PUNTO_SALIDA_INTERIOR: Vector2 = Vector2(0, 36)
const PUNTO_PARCELA: Vector2 = Vector2(-24, 16)
const FRAMES_DE_AJUSTE: int = 3

@export var multiplicador_reloj: float = 40.0

@onready var _reloj: RelojMundo = $RelojMundo
@onready var _interior: Node2D = $Interior
@onready var _transicion: TransicionDormir = $TransicionDormir


func _ready() -> void:
	super()
	_reloj.multiplicador = multiplicador_reloj
	_reloj.process_mode = Node.PROCESS_MODE_DISABLED


func _ejecutar() -> void:
	var vista := _campo.get_child(0) as ParcelaVista
	_dejar_sembrada_y_regada(vista.parcela)
	_reloj.process_mode = Node.PROCESS_MODE_INHERIT
	await _narrar("1. Amanece: el reloj corre (acelerado solo en la demo)", 1.2)
	_reloj.process_mode = Node.PROCESS_MODE_DISABLED
	await _ir_a(PUNTO_PUERTA)
	await _interactuar("2. E en la puerta: entra a la casa")
	await _ir_a(_interior.position + PUNTO_CAMA)
	_jugador.mirar_hacia(Vector2.LEFT)
	await _interactuar("3. E en la cama: a dormir")
	await _narrar("4. Nuevo día: el HUD marca Día 2, 06:00", 1.0)
	await _ir_a(_interior.position + PUNTO_SALIDA_INTERIOR)
	await _interactuar("5. Sale de la casa por la puerta")
	await _ir_a(PUNTO_PARCELA)
	_jugador.mirar_hacia(Vector2.RIGHT)
	await _narrar("6. La tierra se secó y la planta creció", 1.8)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _dejar_sembrada_y_regada(parcela: Parcela) -> void:
	parcela.preparar()
	parcela.sembrar(FabricaSelectorHerramientas.CULTIVO_INICIAL)
	parcela.regar()
	parcela.abonar(Parcela.LLENO)


func _interactuar(mensaje: String) -> void:
	await _narrar(mensaje, 0.5)
	await _esperar_frames_de_fisica()
	await _esperar_libre()
	if _jugador.interactuar():
		await _transicion.transicion_terminada
	await _esperar(0.4)


func _ir_a(destino: Vector2) -> void:
	await _mover_en_eje(true, destino.x)
	await _mover_en_eje(false, destino.y)
	await _esperar_frames_de_fisica()


func _mover_en_eje(horizontal: bool, objetivo: float) -> void:
	var direccion: float = signf(objetivo - _coordenada(horizontal))
	if direccion == 0.0:
		return
	var restante: float = TIEMPO_MAXIMO_CAMINATA
	_jugador.entrada_externa = Vector2(direccion, 0.0) if horizontal else Vector2(0.0, direccion)
	while signf(objetivo - _coordenada(horizontal)) == direccion and restante > 0.0:
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
	_jugador.entrada_externa = Vector2.ZERO


func _coordenada(horizontal: bool) -> float:
	return _jugador.position.x if horizontal else _jugador.position.y


func _esperar_frames_de_fisica() -> void:
	for i in FRAMES_DE_AJUSTE:
		await get_tree().physics_frame
