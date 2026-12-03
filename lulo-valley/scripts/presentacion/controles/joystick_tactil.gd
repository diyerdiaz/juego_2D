class_name JoystickTactil
extends ControlTactil
## Joystick virtual fijo: el dedo mueve la palanca y se envían las cuatro acciones de movimiento
## con fuerza analógica. La zona que acepta el toque es mayor que el dibujo, para no fallar.

const RADIO_BASE: float = 64.0
const RADIO_PALANCA: float = 28.0
const LADO_ZONA: float = 200.0
const ZONA_MUERTA: float = 0.2

var _logica := LogicaJoystick.new(RADIO_BASE, ZONA_MUERTA)
var _palanca: Vector2 = Vector2.ZERO
var _activo: bool = false
var _enviadas: Dictionary = {}


func _init() -> void:
	super._init()
	custom_minimum_size = Vector2(LADO_ZONA, LADO_ZONA)
	size = custom_minimum_size


func tocar(posicion: Vector2) -> void:
	_activo = true
	arrastrar(posicion)


func arrastrar(posicion: Vector2) -> void:
	var desplazamiento: Vector2 = posicion - get_global_rect().get_center()
	_palanca = desplazamiento.limit_length(RADIO_BASE)
	_enviar(_logica.fuerzas(_logica.vector(desplazamiento)))
	queue_redraw()


func soltar() -> void:
	if not _activo:
		return
	_activo = false
	_palanca = Vector2.ZERO
	_enviar(_logica.fuerzas(Vector2.ZERO))
	queue_redraw()


func _exit_tree() -> void:
	soltar()


func _enviar(fuerzas: Dictionary) -> void:
	for accion: StringName in fuerzas:
		var fuerza: float = fuerzas[accion] as float
		if not is_equal_approx(fuerza, _enviadas.get(accion, 0.0) as float):
			_enviadas[accion] = fuerza
			EmisorAccion.emitir(accion, fuerza > 0.0, fuerza)


func _draw() -> void:
	var centro: Vector2 = size / 2.0
	draw_circle(centro, RADIO_BASE, COLOR_FONDO)
	draw_arc(centro, RADIO_BASE, 0.0, TAU, 64, COLOR_BORDE, GROSOR_BORDE, true)
	var color: Color = COLOR_FONDO_PULSADO if _activo else COLOR_BORDE
	draw_circle(centro + _palanca, RADIO_PALANCA, color)
