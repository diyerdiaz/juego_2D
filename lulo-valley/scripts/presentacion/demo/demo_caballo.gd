class_name DemoCaballo
extends Node2D
## Demostración guionizada del caballo: pasta, el jugador lo monta, cabalga y se desmonta.

signal demo_terminada

const POSICION_JUGADOR: Vector2 = Vector2(-110, 0)
const PARADA_JUGADOR_X: float = -40.0
const TIEMPO_MAXIMO_CAMINATA: float = 3.0
const SUAVIZADO_CAMARA: float = 0.12
const PREFIJO_GALOPE: String = "montado_galope"

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var galopes_vistos: int = 0

@onready var _caballo: Caballo = $Caballo
@onready var _jugador: Jugador = $Jugador
@onready var _camara: Camera2D = $Camera2D
@onready var _sprite_caballo: AnimatedSprite2D = $Caballo/AnimatedSprite2D
@onready var _texto: Label = $Narracion/Texto


func _ready() -> void:
	_jugador.position = POSICION_JUGADOR
	_jugador.control_manual = false
	_jugador.mirar_hacia(Vector2.RIGHT)
	_caballo.vagar = false
	_caballo.control_manual = false
	_camara.position = _objetivo_camara()
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _physics_process(_delta: float) -> void:
	_camara.position = _camara.position.lerp(_objetivo_camara(), SUAVIZADO_CAMARA)


func _objetivo_camara() -> Vector2:
	if _caballo.tiene_jinete():
		return _caballo.position
	return _caballo.position.lerp(_jugador.position, 0.5)


func _ejecutar() -> void:
	await _narrar("1. El caballo pasta tranquilo en el prado", 2.0, _caballo.pastar)
	await _narrar("2. El jugador se acerca", 0.1)
	await _acercar_al_caballo()
	await _narrar("3. Pulsa E y monta el caballo", 1.0)
	_jugador.interactuar()
	await _narrar("4. A galopar: patas que se estiran y se recogen", 0.6)
	await _galopar(Vector2.RIGHT, 1.3)
	await _galopar(Vector2.DOWN, 0.7)
	await _galopar(Vector2.LEFT, 1.3)
	await _galopar(Vector2.UP, 0.7)
	await _narrar("5. Se detiene y se desmonta", 0.8)
	_caballo.desmontar()
	await _narrar("Fin de la demostración", 1.0)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _acercar_al_caballo() -> void:
	var restante: float = TIEMPO_MAXIMO_CAMINATA
	_jugador.entrada_externa = Vector2.RIGHT
	while _jugador.position.x < PARADA_JUGADOR_X and restante > 0.0:
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
	_jugador.entrada_externa = Vector2.ZERO
	await _esperar_fisica(3)
	await _esperar(0.4)


func _galopar(direccion: Vector2, segundos: float) -> void:
	_caballo.entrada_externa = direccion
	await _esperar_fisica(2)
	if _sprite_caballo.animation.begins_with(PREFIJO_GALOPE):
		galopes_vistos += 1
	await _esperar(segundos)
	_caballo.entrada_externa = Vector2.ZERO
	await _esperar(0.15)


func _narrar(mensaje: String, pausa: float, accion: Callable = Callable()) -> void:
	_texto.text = mensaje
	if accion.is_valid():
		accion.call()
	await _esperar(pausa)


func _esperar_fisica(cuadros: int) -> void:
	for _i in cuadros:
		await get_tree().physics_frame


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos * ritmo).timeout
