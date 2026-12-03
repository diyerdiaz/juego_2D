class_name ControlesTactiles
extends CanvasLayer
## Controles en pantalla para celular y navegador del celular: joystick a la izquierda y botones
## a la derecha. Solo se muestran si el detector (inyectable) dice que hay pantalla táctil.
## Cada dedo se asigna a un control, así se puede caminar y pulsar a la vez.

## Centro del botón respecto a la esquina inferior derecha (negativo = hacia dentro).
const BOTONES_ABAJO: Array[Dictionary] = [
	{
		"accion": &"usar_herramienta",
		"etiqueta": "Usar",
		"lado": 92.0,
		"x": -76.0,
		"y": -76.0,
		"fuente": 20
	},
	{
		"accion": &"interactuar",
		"etiqueta": "E",
		"lado": 80.0,
		"x": -186.0,
		"y": -64.0,
		"fuente": 30
	},
	{
		"accion": &"herramienta_siguiente",
		"etiqueta": "Cambiar",
		"lado": 68.0,
		"x": -60.0,
		"y": -178.0,
		"fuente": 14
	},
	{
		"accion": &"abrir_inventario",
		"etiqueta": "Mochila",
		"lado": 68.0,
		"x": -160.0,
		"y": -160.0,
		"fuente": 14
	},
]
## Centro respecto a la esquina superior derecha, bajo la barra del HUD.
const BOTONES_ARRIBA: Array[Dictionary] = [
	{
		"accion": &"menu_eventos",
		"etiqueta": "Eventos",
		"lado": 64.0,
		"x": -44.0,
		"y": 104.0,
		"fuente": 14
	},
]
const AVISOS_DE_FOCO_PERDIDO: Array[int] = [
	NOTIFICATION_APPLICATION_FOCUS_OUT,
	NOTIFICATION_WM_WINDOW_FOCUS_OUT,
	NOTIFICATION_APPLICATION_PAUSED,
]
const MARGEN_JOYSTICK: Vector2 = Vector2(110.0, -110.0)

var _detector: Callable = DeteccionTactil.hay_pantalla_tactil
var _botones: Dictionary = {}
var _joystick: JoystickTactil
var _toques: Dictionary = {}
var _raiz: Control


func configurar(detector: Callable) -> void:
	_detector = detector


func boton(accion: StringName) -> BotonTactil:
	return _botones.get(accion) as BotonTactil


func joystick() -> JoystickTactil:
	return _joystick


func _ready() -> void:
	_construir()
	visible = _detector.call() as bool


func _input(evento: InputEvent) -> void:
	procesar_evento(evento)


func _notification(aviso: int) -> void:
	if aviso in AVISOS_DE_FOCO_PERDIDO:
		soltar_todo()


func soltar_todo() -> void:
	for control: Node in _toques.values():
		(control as ControlTactil).soltar()
	_toques.clear()
	if _joystick != null:
		_joystick.soltar()
	for accion: StringName in _botones:
		(_botones[accion] as BotonTactil).soltar()


func procesar_evento(evento: InputEvent) -> void:
	if not visible:
		return
	if evento is InputEventScreenTouch:
		var toque := evento as InputEventScreenTouch
		_al_tocar(toque.index, toque.position, toque.pressed and not toque.canceled)
	elif evento is InputEventScreenDrag:
		var arrastre := evento as InputEventScreenDrag
		_al_arrastrar(arrastre.index, arrastre.position)


func _al_tocar(indice: int, posicion: Vector2, pulsado: bool) -> void:
	if pulsado:
		var control: ControlTactil = _control_en(posicion)
		if control != null:
			_toques[indice] = control
			control.tocar(posicion)
	elif _toques.has(indice):
		(_toques[indice] as ControlTactil).soltar()
		_toques.erase(indice)


func _al_arrastrar(indice: int, posicion: Vector2) -> void:
	if _toques.has(indice):
		(_toques[indice] as ControlTactil).arrastrar(posicion)


func _control_en(posicion: Vector2) -> ControlTactil:
	for hijo: Node in _raiz.get_children():
		var control := hijo as ControlTactil
		if control != null and control.contiene(posicion):
			return control
	return null


func _construir() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_raiz)
	_joystick = JoystickTactil.new()
	_raiz.add_child(_joystick)
	_ubicar(_joystick, Control.PRESET_BOTTOM_LEFT, MARGEN_JOYSTICK)
	_crear_botones(BOTONES_ABAJO, Control.PRESET_BOTTOM_RIGHT)
	_crear_botones(BOTONES_ARRIBA, Control.PRESET_TOP_RIGHT)


func _crear_botones(definiciones: Array[Dictionary], ancla: Control.LayoutPreset) -> void:
	for datos: Dictionary in definiciones:
		var nuevo := BotonTactil.new()
		var accion: StringName = datos["accion"] as StringName
		var lado: float = datos["lado"] as float
		nuevo.configurar(accion, datos["etiqueta"] as String, lado, datos["fuente"] as int)
		_raiz.add_child(nuevo)
		_ubicar(nuevo, ancla, Vector2(datos["x"] as float, datos["y"] as float))
		_botones[accion] = nuevo


func _ubicar(control: Control, ancla: Control.LayoutPreset, centro: Vector2) -> void:
	control.set_anchors_preset(ancla)
	var mitad: Vector2 = control.size / 2.0
	control.offset_left = centro.x - mitad.x
	control.offset_right = centro.x + mitad.x
	control.offset_top = centro.y - mitad.y
	control.offset_bottom = centro.y + mitad.y
