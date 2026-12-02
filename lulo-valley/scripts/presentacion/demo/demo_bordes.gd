class_name DemoBordes
extends Node2D
## Demostración guionizada: el jugador camina hacia el borde sur y luego el oeste del mapa
## y las paredes invisibles lo detienen dentro del pasto.

signal demo_terminada

const POSICION_INICIAL: Vector2 = Vector2(-300, 380)
const ZOOM_DEMO: Vector2 = Vector2(2, 2)
const TIEMPO_MAXIMO_TRAMO: float = 4.0
const FRAMES_PARA_DAR_POR_BLOQUEADO: int = 8
const AVANCE_MINIMO: float = 0.2
const MARGEN_BORDE: float = 24.0
const PAUSA_CORTA: float = 0.8

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var llego_al_borde_sur: bool = false
var llego_al_borde_oeste: bool = false
var sigue_dentro: bool = true

@onready var _jugador: Jugador = $Granja/Jugador
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _area: Rect2 = ($Granja/BordesMapa as BordesMapa).area
@onready var _texto: Label = $Narracion/Texto


func _ready() -> void:
	_jugador.position = POSICION_INICIAL
	_jugador.control_manual = false
	_camara.zoom = ZOOM_DEMO
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	await _narrar("1. El jugador camina hacia el borde sur del mapa", PAUSA_CORTA)
	llego_al_borde_sur = await _empujar(Vector2.DOWN, _area.end.y)
	await _narrar("Una pared invisible lo detiene: no sale del mapa", PAUSA_CORTA)
	await _narrar("2. Ahora camina hacia el borde oeste", PAUSA_CORTA)
	llego_al_borde_oeste = await _empujar(Vector2.LEFT, _area.position.x)
	await _narrar("Tampoco puede salir por aquí", PAUSA_CORTA)
	await _narrar("Fin de la demostración", PAUSA_CORTA)
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


## Camina en `direccion` hasta quedar bloqueado. Devuelve true si se detuvo cerca del borde.
func _empujar(direccion: Vector2, borde: float) -> bool:
	var restante: float = TIEMPO_MAXIMO_TRAMO
	var parado: int = 0
	while restante > 0.0 and parado < FRAMES_PARA_DAR_POR_BLOQUEADO:
		var antes: Vector2 = _jugador.position
		_jugador.entrada_externa = direccion
		await get_tree().physics_frame
		restante -= get_physics_process_delta_time()
		sigue_dentro = sigue_dentro and _area.has_point(_jugador.position)
		parado = parado + 1 if antes.distance_to(_jugador.position) < AVANCE_MINIMO else 0
	_jugador.entrada_externa = Vector2.ZERO
	var eje: float = _jugador.position.dot(direccion.abs())
	return parado >= FRAMES_PARA_DAR_POR_BLOQUEADO and absf(borde - eje) < MARGEN_BORDE


func _narrar(mensaje: String, pausa: float) -> void:
	_texto.text = mensaje
	await get_tree().create_timer(pausa * ritmo).timeout
