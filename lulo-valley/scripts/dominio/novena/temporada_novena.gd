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


## Comparte con TemporadaNavidad la fuente de fecha y el modo forzado; solo el rango es propio.
static func esta_activa(fecha: Dictionary = {}, forzada: bool = false) -> bool:
	if forzada or TemporadaNavidad.forzada():
		return true
	if TemporadaNavidad.suprimida():
		return false
	return es_temporada_novena(TemporadaNavidad.fecha_o_sistema(fecha))
