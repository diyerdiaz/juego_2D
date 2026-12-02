class_name DatosCicloDia
extends Resource
## Color de la luz del mundo según la hora: pares (minuto del día, color) que se interpolan.
## El día es circular: pasada la medianoche vuelve al principio (la madrugada es noche).

@export var minutos: PackedInt32Array = PackedInt32Array()
@export var colores: PackedColorArray = PackedColorArray()
@export var color_interior: Color = Color.WHITE


func es_valido() -> bool:
	if minutos.is_empty() or minutos.size() != colores.size():
		return false
	for indice in range(1, minutos.size()):
		if minutos[indice] <= minutos[indice - 1]:
			return false
	return minutos[0] >= 0 and minutos[minutos.size() - 1] < Calendario.MINUTOS_POR_DIA


func color_en(minuto_del_dia: float) -> Color:
	var dia: float = float(Calendario.MINUTOS_POR_DIA)
	var minuto: float = fposmod(minuto_del_dia, dia)
	var anterior: int = _clave_anterior(minuto)
	var siguiente: int = (anterior + 1) % minutos.size()
	var desde: float = float(minutos[anterior])
	if desde > minuto:
		desde -= dia
	var hasta: float = float(minutos[siguiente])
	if hasta <= desde:
		hasta += dia
	return colores[anterior].lerp(colores[siguiente], (minuto - desde) / (hasta - desde))


## Índice de la última clave que no pasa de `minuto`; si no hay ninguna, la última (de ayer).
func _clave_anterior(minuto: float) -> int:
	var elegido: int = minutos.size() - 1
	for indice in minutos.size():
		if float(minutos[indice]) <= minuto:
			elegido = indice
	return elegido
