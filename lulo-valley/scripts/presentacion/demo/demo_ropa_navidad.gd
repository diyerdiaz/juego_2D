class_name DemoRopaNavidad
extends Node2D
## Demostración guionizada de la ropa navideña del jugador en la granja real: en diciembre
## camina en las cuatro direcciones, queda quieto y usa una herramienta con gorro, saco y
## bufanda; luego una vista previa fuerza una fecha de julio y vuelve la ropa normal.

signal demo_terminada

const ZOOM_DEMO: Vector2 = Vector2(3, 3)
const FECHA_DICIEMBRE: Dictionary = {"year": 2026, "month": 12, "day": 3}
const FECHA_JULIO: Dictionary = {"year": 2026, "month": 7, "day": 15}
const GRUPO_ESTACIONALES: StringName = &"estacionales"
const DIRECCIONES: Array[Vector2] = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]
const TRAMO_CAMINATA: float = 0.55
const PAUSA_QUIETO: float = 1.2
const PAUSA_USO: float = 0.7
const FRAMES_PARA_ANIMAR: int = 3
const TEXTO_DICIEMBRE: String = "1. 3 de diciembre: gorro, saco y bufanda de Navidad"
const TEXTO_QUIETO: String = "2. Quieto, el gorro sube y baja al respirar"
const TEXTO_HERRAMIENTA: String = "3. Usa la herramienta con la ropa navideña"
const TEXTO_JULIO: String = "4. Vista previa: 15 de julio, vuelve la ropa normal"

@export var ritmo: float = 1.0
@export var ejecutar_al_iniciar: bool = true
@export var salir_al_terminar: bool = true

var animaciones_navidenas: Array[StringName] = []
var siempre_vestido_de_navidad: bool = true
var ropa_normal_en_julio: bool = false

var _modo_previo: TemporadaNavidad.Modo = TemporadaNavidad.Modo.AUTOMATICO
var _fecha_previa: Dictionary = {}
var _en_julio: bool = false

@onready var _jugador: Jugador = $Granja/Jugador
@onready var _sprite: AnimatedSprite2D = $Granja/Jugador/AnimatedSprite2D
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _texto: Label = $Narracion/Texto


func _enter_tree() -> void:
	_modo_previo = TemporadaNavidad.modo
	_fecha_previa = TemporadaNavidad.fecha_forzada
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	TemporadaNavidad.fecha_forzada = FECHA_DICIEMBRE


func _exit_tree() -> void:
	TemporadaNavidad.modo = _modo_previo
	TemporadaNavidad.fecha_forzada = _fecha_previa


func _ready() -> void:
	_jugador.global_position = ($Granja/Casa/MarcadorSalida as Node2D).global_position
	_jugador.control_manual = false
	_camara.zoom = ZOOM_DEMO
	_camara.reset_smoothing()
	if ejecutar_al_iniciar:
		_ejecutar.call_deferred()


func _ejecutar() -> void:
	_texto.text = TEXTO_DICIEMBRE
	for direccion: Vector2 in DIRECCIONES:
		await _caminar(direccion)
	await _quieto()
	await _usar_herramienta()
	await _volver_a_julio()
	demo_terminada.emit()
	if salir_al_terminar:
		get_tree().quit()


func _caminar(direccion: Vector2) -> void:
	_jugador.entrada_externa = direccion
	await _frames_de_animacion()
	_registrar_ropa()
	await _esperar(TRAMO_CAMINATA)
	_jugador.entrada_externa = Vector2.ZERO
	await _esperar(PAUSA_USO / 2.0)


func _quieto() -> void:
	_texto.text = TEXTO_QUIETO
	_jugador.mirar_hacia(Vector2.DOWN)
	await _frames_de_animacion()
	_registrar_ropa()
	await _esperar(PAUSA_QUIETO)


func _usar_herramienta() -> void:
	_texto.text = TEXTO_HERRAMIENTA
	_jugador.herramienta_usada.emit(Vector2.DOWN)
	await _frames_de_animacion()
	_registrar_ropa()
	await _esperar(PAUSA_USO)


func _volver_a_julio() -> void:
	_texto.text = TEXTO_JULIO
	_en_julio = true
	TemporadaNavidad.fecha_forzada = FECHA_JULIO
	get_tree().call_group(GRUPO_ESTACIONALES, "aplicar")
	await _caminar(Vector2.RIGHT)
	await _caminar(Vector2.DOWN)
	ropa_normal_en_julio = not _lleva_ropa_navidena()
	await _esperar(PAUSA_QUIETO)


func _registrar_ropa() -> void:
	if _en_julio:
		return
	var navidena: bool = _lleva_ropa_navidena()
	siempre_vestido_de_navidad = siempre_vestido_de_navidad and navidena
	if navidena and not animaciones_navidenas.has(_sprite.animation):
		animaciones_navidenas.append(_sprite.animation)


func _lleva_ropa_navidena() -> bool:
	var ropa := _jugador.get_node("RopaEstacional") as RopaEstacional
	return _sprite.sprite_frames == ropa.frames_navidad


func _frames_de_animacion() -> void:
	for _i: int in FRAMES_PARA_ANIMAR:
		await get_tree().physics_frame


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos * ritmo).timeout
