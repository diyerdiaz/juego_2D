class_name TemporadaNavidad
extends RefCounted
## Dice si la Navidad está activa: de diciembre al 6 de enero. El modo permite forzarla.

enum Modo { AUTOMATICO, ACTIVADA, DESACTIVADA }

const MES_INICIO: int = 12
const MES_FIN: int = 1
const DIA_FIN: int = 6

static var modo: Modo = Modo.AUTOMATICO


static func esta_activa(fecha: Dictionary = {}) -> bool:
	if modo == Modo.ACTIVADA:
		return true
	if modo == Modo.DESACTIVADA:
		return false
	var dia_actual: Dictionary = fecha if not fecha.is_empty() else Time.get_date_dict_from_system()
	return _en_temporada(dia_actual["month"] as int, dia_actual["day"] as int)


static func _en_temporada(mes: int, dia: int) -> bool:
	return mes == MES_INICIO or (mes == MES_FIN and dia <= DIA_FIN)
