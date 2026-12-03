class_name EventoDePrueba
extends EventoFestivo
## Evento mínimo para probar el GestorEventos: anota que se inició y termina cuando se le pide.

var iniciado: bool = false
var cartel_visible_al_iniciar: bool = false
var anfitrion_al_iniciar: Node = null


func iniciar() -> void:
	iniciado = true
	anfitrion_al_iniciar = anfitrion
	cartel_visible_al_iniciar = cartel != null and cartel.esta_visible()


func terminar_ya() -> void:
	evento_terminado.emit()


static func crear_escena() -> PackedScene:
	var raiz := EventoDePrueba.new()
	var escena := PackedScene.new()
	escena.pack(raiz)
	raiz.free()
	return escena
