class_name LogicaJoystick
extends RefCounted
## Convierte el desplazamiento del dedo en un vector de fuerza (0 a 1) y en fuerzas por acción.

const ARRIBA: StringName = &"mover_arriba"
const ABAJO: StringName = &"mover_abajo"
const IZQUIERDA: StringName = &"mover_izquierda"
const DERECHA: StringName = &"mover_derecha"

var _radio: float
var _zona_muerta: float


func _init(radio: float, zona_muerta: float) -> void:
	_radio = radio
	_zona_muerta = zona_muerta


## Desplazamiento en píxeles desde el centro; devuelve dirección con fuerza analógica.
func vector(desplazamiento: Vector2) -> Vector2:
	var fraccion: float = minf(desplazamiento.length() / _radio, 1.0)
	if fraccion <= _zona_muerta:
		return Vector2.ZERO
	var fuerza: float = (fraccion - _zona_muerta) / (1.0 - _zona_muerta)
	return desplazamiento.normalized() * fuerza


func fuerzas(direccion: Vector2) -> Dictionary:
	return {
		ARRIBA: maxf(-direccion.y, 0.0),
		ABAJO: maxf(direccion.y, 0.0),
		IZQUIERDA: maxf(-direccion.x, 0.0),
		DERECHA: maxf(direccion.x, 0.0),
	}
