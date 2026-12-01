class_name RelojMundo
extends Node
## Hace correr el calendario con el tiempo real. Respeta la pausa (no es PROCESS_MODE_ALWAYS).

@export var multiplicador: float = 1.0


func _process(delta: float) -> void:
	EstadoJuego.calendario.avanzar(delta * multiplicador)
