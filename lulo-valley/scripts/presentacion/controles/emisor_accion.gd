class_name EmisorAccion
extends RefCounted
## Envía acciones del InputMap como eventos reales (los nodos que escuchan `_unhandled_input`
## los reciben igual que con el teclado) y mantiene el estado para `Input.is_action_pressed`.


static func emitir(accion: StringName, pulsado: bool, fuerza: float = 1.0) -> void:
	var evento := InputEventAction.new()
	evento.action = accion
	evento.pressed = pulsado
	evento.strength = fuerza if pulsado else 0.0
	# action_press fija el estado al instante; el InputEventAction llega a _unhandled_input.
	if pulsado:
		Input.action_press(accion, fuerza)
	else:
		Input.action_release(accion)
	Input.parse_input_event(evento)
