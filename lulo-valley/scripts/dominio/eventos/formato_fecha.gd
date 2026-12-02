class_name FormatoFecha
extends RefCounted
## Fechas en español para los carteles: "7 de diciembre" o, para un rango, "16 al 24 de diciembre".

const MESES: Array[String] = [
	"enero",
	"febrero",
	"marzo",
	"abril",
	"mayo",
	"junio",
	"julio",
	"agosto",
	"septiembre",
	"octubre",
	"noviembre",
	"diciembre",
]


static func dia_y_mes(dia: int, mes: int) -> String:
	if mes < 1 or mes > MESES.size():
		return ""
	return "%d de %s" % [dia, MESES[mes - 1]]


## Un solo día si `dia_fin` es 0 o no pasa de `dia`; si no, "<dia> al <dia_fin> de <mes>".
static func rango(dia: int, dia_fin: int, mes: int) -> String:
	if dia_fin <= dia:
		return dia_y_mes(dia, mes)
	if mes < 1 or mes > MESES.size():
		return ""
	return "%d al %s" % [dia, dia_y_mes(dia_fin, mes)]
