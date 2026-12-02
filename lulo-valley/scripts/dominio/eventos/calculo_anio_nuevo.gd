class_name CalculoAnioNuevo
extends RefCounted
## Año que empieza en el Año nuevo, calculado de la fecha (nunca escrito a mano): del 1 de
## enero en adelante es el año de la fecha; en diciembre es el siguiente.


static func anio_que_empieza(fecha: Dictionary) -> int:
	if not fecha.has("year") or not fecha.has("month"):
		return 0
	var anio: int = fecha["year"] as int
	var mes: int = fecha["month"] as int
	if mes == DatosEventoFestivo.MESES:
		return anio + 1
	return anio
