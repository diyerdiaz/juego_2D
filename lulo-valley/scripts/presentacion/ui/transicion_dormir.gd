class_name TransicionDormir
extends CanvasLayer
## Fundido a negro y de vuelta (con "Día N" al dormir). Detiene el mundo (pausa) mientras dura.
## También sirve para los traslados: `ejecutar` corre una acción mientras la pantalla está en negro.

signal transicion_terminada

@export var duracion_fundido: float = 0.5
@export var duracion_texto: float = 0.5

var _activa: bool = false
var _activa_es_dormir: bool = false
var _dormir_pendiente: bool = false

@onready var _fondo: ColorRect = %Fondo
@onready var _texto: Label = %Texto


func _ready() -> void:
	BusEventos.dormir_solicitado.connect(_iniciar)


func _exit_tree() -> void:
	if _activa:
		get_tree().paused = false


func _iniciar() -> void:
	ejecutar(_dormir, true)


func ejecutar(en_negro: Callable, con_texto: bool) -> void:
	var es_dormir: bool = en_negro == _dormir
	if _activa:
		_dormir_pendiente = _dormir_pendiente or (es_dormir and not _activa_es_dormir)
		return
	_activa = true
	_activa_es_dormir = es_dormir
	get_tree().paused = true
	_texto.modulate.a = 0.0
	var tween: Tween = create_tween()
	tween.tween_property(_fondo, "modulate:a", 1.0, duracion_fundido)
	tween.tween_callback(en_negro)
	if con_texto:
		tween.tween_property(_texto, "modulate:a", 1.0, duracion_texto / 2.0)
		tween.tween_interval(duracion_texto / 2.0)
	tween.tween_property(_fondo, "modulate:a", 0.0, duracion_fundido)
	tween.parallel().tween_property(_texto, "modulate:a", 0.0, duracion_fundido)
	tween.tween_callback(_terminar)


func _dormir() -> void:
	EstadoJuego.calendario.dormir()
	_texto.text = "Día %d" % EstadoJuego.calendario.dia


func _terminar() -> void:
	get_tree().paused = false
	_activa = false
	_activa_es_dormir = false
	transicion_terminada.emit()
	if _dormir_pendiente:
		_dormir_pendiente = false
		ejecutar(_dormir, true)
