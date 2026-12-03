class_name MenuEventos
extends CanvasLayer
## Menú de vista previa de eventos festivos (tecla F9). Lista los eventos; al elegir uno avisa
## con `evento_elegido`. Pausa el juego mientras está abierto y solo la devuelve si él la puso.

signal evento_elegido(datos: DatosEventoFestivo)

const ACCION: StringName = &"menu_eventos"
const FORMATO_BOTON: String = "%s   (%02d/%02d)"

var _eventos: Array[DatosEventoFestivo] = []
var _abierto: bool = false
var _pausa_previa: bool = false

@onready var _lista: VBoxContainer = %Lista
@onready var _boton_cerrar: Button = %BotonCerrar


func _ready() -> void:
	visible = false
	_boton_cerrar.pressed.connect(cerrar)


func _exit_tree() -> void:
	cerrar()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed(ACCION):
		alternar()
		get_viewport().set_input_as_handled()
	elif _abierto and evento.is_action_pressed(&"ui_cancel"):
		cerrar()
		get_viewport().set_input_as_handled()


func configurar(eventos: Array[DatosEventoFestivo]) -> void:
	_eventos = eventos


func esta_abierto() -> bool:
	return _abierto


func boton_cerrar() -> Button:
	return _boton_cerrar


func botones() -> Array[Button]:
	var encontrados: Array[Button] = []
	for hijo: Node in _lista.get_children():
		var boton := hijo as Button
		if boton != null and not boton.is_queued_for_deletion():
			encontrados.append(boton)
	return encontrados


func alternar() -> void:
	if _abierto:
		cerrar()
	else:
		abrir()


func abrir() -> void:
	if _abierto:
		return
	_abierto = true
	_pausa_previa = get_tree().paused
	get_tree().paused = true
	_rellenar()
	visible = true
	_enfocar_primero()


func cerrar() -> void:
	if not _abierto:
		return
	_abierto = false
	visible = false
	get_tree().paused = _pausa_previa


## Cierra el menú, devuelve el juego y avisa del evento elegido.
func elegir(datos: DatosEventoFestivo) -> void:
	cerrar()
	evento_elegido.emit(datos)


func _rellenar() -> void:
	for hijo: Node in _lista.get_children():
		_lista.remove_child(hijo)
		hijo.queue_free()
	for datos: DatosEventoFestivo in _eventos:
		_lista.add_child(_crear_boton(datos))


func _crear_boton(datos: DatosEventoFestivo) -> Button:
	var boton := Button.new()
	boton.text = FORMATO_BOTON % [datos.nombre, datos.dia, datos.mes]
	boton.pressed.connect(elegir.bind(datos))
	return boton


func _enfocar_primero() -> void:
	var primeros: Array[Button] = botones()
	if not primeros.is_empty():
		primeros[0].grab_focus()
