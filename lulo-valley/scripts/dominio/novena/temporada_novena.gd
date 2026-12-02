class_name TemporadaNovena
extends RefCounted
## Cuándo se reza la novena de aguinaldos: del 16 al 24 de diciembre.

const MES: int = 12
const DIA_INICIO: int = 16
const DIA_FIN: int = 24


static func es_temporada_novena(fecha: Dictionary) -> bool:
	if not fecha.has("month") or not fecha.has("day"):
		return false
	var dia: int = fecha["day"] as int
	return fecha["month"] as int == MES and dia >= DIA_INICIO and dia <= DIA_FIN


static func esta_activa(fecha: Dictionary, forzada: bool) -> bool:
	return forzada or es_temporada_novena(fecha)
