class_name IndiceEventos
extends Resource
## Lista explícita de las fichas de eventos festivos. Se referencia con ext_resource, así que
## viaja en la exportación sin depender de listar carpetas en el juego exportado.

@export var eventos: Array[DatosEventoFestivo] = []
