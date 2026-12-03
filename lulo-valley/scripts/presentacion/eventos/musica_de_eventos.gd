class_name MusicaDeEventos
extends RefCounted
## Música de los eventos festivos sobre las primitivas de `Sonido`. Suena mientras haya algún
## evento con música activo; se apaga al terminar el último, al retirarlo o al acabar el día.

var _activos: Dictionary[StringName, bool] = {}
var _calendario: Calendario


func al_iniciar(datos: DatosEventoFestivo) -> void:
	if datos.musica == &"" or not Sonido.musica(datos.musica):
		return
	_activos[datos.id] = true
	_vigilar_dia()


func al_terminar(datos: DatosEventoFestivo) -> void:
	soltar(datos.id)


func soltar(id: StringName) -> void:
	if _activos.erase(id) and _activos.is_empty():
		_apagar()


func detener() -> void:
	if not _activos.is_empty():
		_activos.clear()
		_apagar()


func _apagar() -> void:
	_dejar_de_vigilar_dia()
	Sonido.detener_musica()


func _vigilar_dia() -> void:
	if _calendario == EstadoJuego.calendario:
		return
	_dejar_de_vigilar_dia()
	_calendario = EstadoJuego.calendario
	_calendario.dia_terminado.connect(_al_terminar_el_dia)


func _dejar_de_vigilar_dia() -> void:
	if _calendario != null and _calendario.dia_terminado.is_connected(_al_terminar_el_dia):
		_calendario.dia_terminado.disconnect(_al_terminar_el_dia)
	_calendario = null


func _al_terminar_el_dia(_dia: int) -> void:
	detener()
