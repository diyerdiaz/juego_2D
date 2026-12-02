class_name Calendario
extends RefCounted
## Reloj y días del juego. Sin nodos: quien lo use le entrega el tiempo real con `avanzar`.

signal minuto_cambiado
signal dia_terminado(dia_que_termina: int)
signal hora_limite_alcanzada

enum Temporada { LLUVIAS, SECA }

const MINUTOS_JUEGO_POR_SEGUNDO_REAL: float = 1.0
const MINUTOS_POR_HORA: int = 60
const HORAS_POR_DIA: int = 24
const MINUTOS_POR_DIA: int = HORAS_POR_DIA * MINUTOS_POR_HORA
const MINUTOS_INICIO_DIA: int = 6 * MINUTOS_POR_HORA
const MINUTOS_HORA_LIMITE: int = 26 * MINUTOS_POR_HORA
const DIAS_POR_TEMPORADA: int = 14
const NOMBRES_TEMPORADA: Dictionary[int, String] = {
	Temporada.LLUVIAS: "Lluvias",
	Temporada.SECA: "Seca",
}

var dia: int = 1
var minutos_del_dia: int = MINUTOS_INICIO_DIA

var _minutos_exactos: float = MINUTOS_INICIO_DIA
var _hora_limite: int = MINUTOS_HORA_LIMITE
var _hora_limite_emitida: bool = false


func avanzar(segundos_reales: float) -> void:
	_minutos_exactos += segundos_reales * MINUTOS_JUEGO_POR_SEGUNDO_REAL
	var entero: int = floori(_minutos_exactos)
	if entero != minutos_del_dia:
		minutos_del_dia = entero
		minuto_cambiado.emit()
	_vigilar_hora_limite()


## Pone el reloj en una hora del día actual sin cruzar la hora límite (no manda a dormir).
func adelantar_a(minutos: int) -> void:
	var destino: int = mini(minutos, _hora_limite - 1)
	_minutos_exactos = destino
	_hora_limite_emitida = false
	if destino == minutos_del_dia:
		return
	minutos_del_dia = destino
	minuto_cambiado.emit()


## Hora límite vigente (la normal, o la postergada por un evento de noche larga).
func hora_limite() -> int:
	return _hora_limite


## Aplaza la hora en que se manda a dormir (p. ej. Nochebuena dura hasta el amanecer).
## Un valor menor que la hora límite normal se ignora.
func postergar_hora_limite(hasta_minutos: int) -> void:
	_hora_limite = maxi(hasta_minutos, MINUTOS_HORA_LIMITE)


## Vuelve a la hora límite normal; si el reloj ya la pasó, se mandará a dormir al avanzar.
func restaurar_hora_limite() -> void:
	_hora_limite = MINUTOS_HORA_LIMITE


func dormir() -> void:
	var dia_que_termina: int = dia
	restaurar_hora_limite()
	dia += 1
	_minutos_exactos = MINUTOS_INICIO_DIA
	minutos_del_dia = MINUTOS_INICIO_DIA
	_hora_limite_emitida = false
	dia_terminado.emit(dia_que_termina)


@warning_ignore("integer_division")
func temporada() -> Temporada:
	var indice: int = ((dia - 1) / DIAS_POR_TEMPORADA) % Temporada.size()
	return indice as Temporada


func nombre_temporada() -> String:
	return NOMBRES_TEMPORADA[temporada()]


@warning_ignore("integer_division")
func texto_hora() -> String:
	var horas: int = (minutos_del_dia / MINUTOS_POR_HORA) % HORAS_POR_DIA
	return "%02d:%02d" % [horas, minutos_del_dia % MINUTOS_POR_HORA]


func _vigilar_hora_limite() -> void:
	if _hora_limite_emitida or minutos_del_dia < _hora_limite:
		return
	_hora_limite_emitida = true
	hora_limite_alcanzada.emit()
