class_name EventoDePrueba
extends EventoFestivo
## Evento mínimo para probar el GestorEventos: anota que se inició y termina cuando se le pide.

var iniciado: bool = false


func iniciar() -> void:
	iniciado = true


func terminar_ya() -> void:
	evento_terminado.emit()


static func crear_escena() -> PackedScene:
	var raiz := EventoDePrueba.new()
	var escena := PackedScene.new()
	escena.pack(raiz)
	raiz.free()
	return escena
