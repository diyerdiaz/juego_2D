class_name RegistroEventos
extends RefCounted
## Catálogo de eventos festivos: lee el índice `datos/eventos/indice_eventos.tres`, que referencia
## cada ficha (no lista carpetas, que en el juego exportado puede fallar).
##
## Cómo añadir un evento (3 pasos):
##   1. Crear su escena (si no es un evento residente en la granja).
##   2. Crear su ficha `datos/eventos/<id>.tres` (DatosEventoFestivo).
##   3. Añadir la ficha a `eventos` en `datos/eventos/indice_eventos.tres`.
## Si se olvida el paso 3, el test del índice falla indicando la ficha que falta.

const INDICE: String = "res://datos/eventos/indice_eventos.tres"
const SUFIJO_REMAP: String = ".remap"
const EXTENSION: String = ".tres"


static func cargar_todos(indice: IndiceEventos = null) -> Array[DatosEventoFestivo]:
	var origen: IndiceEventos = indice if indice != null else load(INDICE) as IndiceEventos
	var lista: Array[DatosEventoFestivo] = []
	if origen == null:
		return lista
	for datos: DatosEventoFestivo in origen.eventos:
		if datos != null:
			lista.append(datos)
	lista.sort_custom(_antes_en_el_calendario)
	return lista


static func buscar(id: StringName, indice: IndiceEventos = null) -> DatosEventoFestivo:
	for datos: DatosEventoFestivo in cargar_todos(indice):
		if datos.id == id:
			return datos
	return null


## Nombre real de un archivo listado: en una exportación aparece como `x.tres.remap`.
static func nombre_de_ficha(archivo: String) -> String:
	return archivo.trim_suffix(SUFIJO_REMAP)


static func errores(lista: Array[DatosEventoFestivo]) -> PackedStringArray:
	var problemas: PackedStringArray = []
	var vistos: Dictionary = {}
	for datos: DatosEventoFestivo in lista:
		if not datos.es_valido():
			problemas.append("Evento inválido: '%s'" % datos.id)
		if vistos.has(datos.id):
			problemas.append("Id repetido: '%s'" % datos.id)
		vistos[datos.id] = true
	return problemas


static func _antes_en_el_calendario(a: DatosEventoFestivo, b: DatosEventoFestivo) -> bool:
	if a.mes != b.mes:
		return a.mes < b.mes
	if a.dia != b.dia:
		return a.dia < b.dia
	return String(a.id) < String(b.id)
