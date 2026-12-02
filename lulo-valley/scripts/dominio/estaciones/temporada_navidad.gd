class_name TemporadaNavidad
extends RefCounted
## Dice si la Navidad está activa: de diciembre al 6 de enero. El modo permite forzarla.

enum Modo { AUTOMATICO, ACTIVADA, DESACTIVADA }

const MES_INICIO: int = 12
const MES_FIN: int = 1
const DIA_FIN: int = 6

static var modo: Modo = Modo.AUTOMATICO
## Fecha que sustituye a la del sistema (vista previa de eventos). Vacía: se usa la del sistema.
static var fecha_forzada: Dictionary = {}


static func esta_activa(fecha: Dictionary = {}) -> bool:
	if forzada():
		return true
	if suprimida():
		return false
	var dia_actual: Dictionary = fecha_o_sistema(fecha)
	return _en_temporada(dia_actual["month"] as int, dia_actual["day"] as int)


static func forzada() -> bool:
	return modo == Modo.ACTIVADA


static func suprimida() -> bool:
	return modo == Modo.DESACTIVADA


## La fecha recibida o, si viene vacía, la del sistema. Fuente única de fecha de las temporadas.
static func fecha_o_sistema(fecha: Dictionary = {}) -> Dictionary:
	if not fecha.is_empty():
		return fecha
	return fecha_forzada if not fecha_forzada.is_empty() else Time.get_date_dict_from_system()


static func _en_temporada(mes: int, dia: int) -> bool:
	return mes == MES_INICIO or (mes == MES_FIN and dia <= DIA_FIN)
