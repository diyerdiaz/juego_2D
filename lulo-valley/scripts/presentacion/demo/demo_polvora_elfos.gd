class_name DemoPolvoraElfos
extends Node2D
## Demostración corta: en la alborada, la pólvora la tiran los elfos (los cohetes salen de ellos).

const ZOOM_DEMO: Vector2 = Vector2(1.6, 1.6)
const FECHA_ALBORADA: Dictionary = {"year": 2026, "month": 12, "day": 1}
const NOMBRE_DEL_EVENTO: StringName = &"alborada_diciembre"
const DURACION: float = 14.0
const ALTURA_CAMARA: float = -70.0

@export var salir_al_terminar: bool = true

var _fecha_previa: Dictionary = {}

@onready var _jugador: Jugador = $Granja/Jugador
@onready var _camara: Camera2D = $Granja/Jugador/Camera2D
@onready var _reloj: RelojMundo = $Granja/RelojMundo
@onready var _gestor: GestorEventos = $Granja/GestorEventos


func _enter_tree() -> void:
	_fecha_previa = TemporadaNavidad.fecha_forzada
	TemporadaNavidad.fecha_forzada = FECHA_ALBORADA


func _exit_tree() -> void:
	TemporadaNavidad.fecha_forzada = _fecha_previa


func _ready() -> void:
	_jugador.control_manual = false
	_camara.zoom = ZOOM_DEMO
	_reloj.multiplicador = 0.0
	_ejecutar.call_deferred()


func _ejecutar() -> void:
	var ficha: DatosEventoFestivo = RegistroEventos.buscar(NOMBRE_DEL_EVENTO)
	EstadoJuego.calendario.adelantar_a(ficha.hora_inicio_juego)
	_gestor.evaluar()
	var alborada := get_node("Granja/AlboradaDiciembre") as AlboradaDiciembre
	_jugador.global_position = alborada.elfos[0].global_position + Vector2(0, 40)
	_camara.offset = Vector2(0, ALTURA_CAMARA)
	_camara.reset_smoothing()
	(alborada.get_node("Fuegos") as FuegosArtificiales).iniciar_espectaculo()
	await get_tree().create_timer(DURACION).timeout
	if salir_al_terminar:
		get_tree().quit()
