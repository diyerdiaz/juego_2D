class_name TemporadaNovena
extends RefCounted
## Cuándo se reza la novena de aguinaldos. Las fechas viven en su ficha de evento festivo
## (`datos/eventos/novena.tres`): del 16 al 24 de diciembre.

const EVENTO: DatosEventoFestivo = preload("res://datos/eventos/novena.tres")


static func es_temporada_novena(fecha: Dictionary) -> bool:
	return EVENTO.ocurre_en(fecha)


## Comparte con TemporadaNavidad la fuente de fecha y el modo forzado; solo el rango es propio.
static func esta_activa(fecha: Dictionary = {}, forzada: bool = false) -> bool:
	if forzada or TemporadaNavidad.forzada():
		return true
	if TemporadaNavidad.suprimida():
		return false
	return es_temporada_novena(TemporadaNavidad.fecha_o_sistema(fecha))
