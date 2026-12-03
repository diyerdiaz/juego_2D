class_name DatosEventoFestivo
extends Resource
## Ficha de un evento festivo: cuándo ocurre (fecha real del sistema y hora del reloj del juego),
## qué escena se instancia y dónde. Cada evento nuevo es un .tres en `datos/eventos/` que se
## añade a `indice_eventos.tres`.

const MESES: int = 12
const DIAS_POR_MES: Array[int] = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

@export var id: StringName = &""
@export var nombre: String = ""
## Mensaje corto (1 o 2 frases) del cartel: qué significa la fecha en la tradición colombiana.
@export_multiline var descripcion: String = ""
@export_range(1, 12) var mes: int = 1
@export_range(1, 31) var dia: int = 1
## Último día del rango (0 = el evento dura solo `dia`).
@export var dia_fin: int = 0
## Minuto del día de juego en que empieza (20:00 = 1200; 00:00 del día de juego = 1440).
@export var hora_inicio_juego: int = 20 * Calendario.MINUTOS_POR_HORA
@export var escena: PackedScene
## Posición en la granja donde se instancia la escena.
@export var posicion: Vector2 = Vector2.ZERO
## Minutos de juego que dura (0 = hasta que la propia escena termine).
@export var duracion_minutos: int = 0
## Nombre del nodo de la granja que ya contiene este evento (no se instancia la escena).
@export var nodo_residente: StringName = &""
## Nombre del nodo residente de la granja en el que se apoya el evento (p. ej. los elfos de la
## novena): el GestorEventos se lo entrega al evento antes de iniciarlo.
@export var nodo_anfitrion: StringName = &""
## Si es mayor que 0, mientras el evento está en marcha la hora límite se aplaza hasta este
## minuto (no se manda a dormir a las 2:00). Debe pasar de la hora límite normal.
@export var extiende_noche_hasta: int = 0
## Música (nombre en el catálogo de `Sonido`) mientras el evento está activo; vacía = ninguna.
@export var musica: StringName = &""


func texto_fecha() -> String:
	return FormatoFecha.rango(dia, dia_fin, mes)


func es_residente() -> bool:
	return nodo_residente != &""


func tiene_anfitrion() -> bool:
	return nodo_anfitrion != &""


func extiende_la_noche() -> bool:
	return extiende_noche_hasta > 0


func ocurre_en(fecha: Dictionary) -> bool:
	if not fecha.has("month") or not fecha.has("day"):
		return false
	var dia_actual: int = fecha["day"] as int
	return fecha["month"] as int == mes and dia_actual >= dia and dia_actual <= _ultimo_dia()


## Hoy si el evento ocurre hoy; si no, el primer día de su próxima ocurrencia.
func proxima_fecha(hoy: Dictionary) -> Dictionary:
	if ocurre_en(hoy):
		return hoy
	var anio: int = hoy["year"] as int
	if _es_anterior(hoy, mes, dia):
		anio += 1
	return {"year": anio, "month": mes, "day": dia}


func es_valido() -> bool:
	return (
		_identificado()
		and _fecha_valida()
		and _hora_valida()
		and _contenido_valido()
		and _noche_valida()
	)


func _ultimo_dia() -> int:
	return maxi(dia, dia_fin)


func _es_anterior(fecha: Dictionary, otro_mes: int, otro_dia: int) -> bool:
	var mes_actual: int = fecha["month"] as int
	if mes_actual != otro_mes:
		return mes_actual > otro_mes
	return (fecha["day"] as int) > otro_dia


func _identificado() -> bool:
	return id != &"" and not nombre.is_empty()


func _fecha_valida() -> bool:
	if mes < 1 or mes > MESES or dia < 1 or dia > DIAS_POR_MES[mes - 1]:
		return false
	return dia_fin == 0 or (dia_fin >= dia and dia_fin <= DIAS_POR_MES[mes - 1])


func _hora_valida() -> bool:
	var dentro_del_dia: bool = hora_inicio_juego >= Calendario.MINUTOS_INICIO_DIA
	return dentro_del_dia and hora_inicio_juego < Calendario.MINUTOS_HORA_LIMITE


func _contenido_valido() -> bool:
	return duracion_minutos >= 0 and (escena != null or es_residente())


func _noche_valida() -> bool:
	return not extiende_la_noche() or extiende_noche_hasta > Calendario.MINUTOS_HORA_LIMITE
