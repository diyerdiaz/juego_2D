extends Node
## TEMPORAL: atajos de depuración. Se elimina cuando exista el calendario (fase del calendario).


func _unhandled_input(evento: InputEvent) -> void:
	if OS.is_debug_build() and evento.is_action_pressed("debug_avanzar_dia"):
		BusEventos.dia_cambiado.emit()
