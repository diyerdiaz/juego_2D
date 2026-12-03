class_name EventoFestivo
extends Node2D
## Base de la escena de un evento festivo. El GestorEventos la instancia, le entrega la fecha
## del evento y llama a `iniciar()`. Al terminar emite `evento_terminado` y el gestor la libera.

signal evento_terminado

const DURACION_DESVANECIDO: float = 1.0

## Fecha (year, month, day) en que ocurre el evento: la escena nunca lee el reloj del sistema.
var fecha: Dictionary = {}
## Cartel que anuncia el evento (lo asigna el GestorEventos); nulo en pruebas aisladas.
var cartel: CartelEvento = null

## Nodo residente en el que se apoya el evento (lo asigna el GestorEventos); nulo si no pide uno.
var anfitrion: Node = null

var _terminando: bool = false


func iniciar() -> void:
	pass


## Cierra el evento con un desvanecido corto y avisa con `evento_terminado`.
func finalizar() -> void:
	if _terminando:
		return
	_terminando = true
	var tween: Tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, DURACION_DESVANECIDO)
	tween.tween_callback(evento_terminado.emit)


func esta_terminando() -> bool:
	return _terminando
