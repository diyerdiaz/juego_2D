extends Node
## Alterna entre pantalla completa y ventana con `alternar_pantalla_completa` (F11).


static func modo_siguiente(actual: DisplayServer.WindowMode) -> DisplayServer.WindowMode:
	if actual == DisplayServer.WINDOW_MODE_FULLSCREEN:
		return DisplayServer.WINDOW_MODE_WINDOWED
	return DisplayServer.WINDOW_MODE_FULLSCREEN


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("alternar_pantalla_completa"):
		DisplayServer.window_set_mode(modo_siguiente(DisplayServer.window_get_mode()))
		get_viewport().set_input_as_handled()
