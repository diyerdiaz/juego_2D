class_name RegistroEventos
extends RefCounted
## Catálogo de eventos festivos: carga todos los .tres de una carpeta. Un evento nuevo solo añade
## su ficha y su escena; ningún código común cambia.

const CARPETA: String = "res://datos/eventos/"
const SUFIJO_REMAP: String = ".remap"
const EXTENSION: String = ".tres"


static func cargar_todos(carpeta: String = CARPETA) -> Array[DatosEventoFestivo]:
	var lista: Array[DatosEventoFestivo] = []
	if not DirAccess.dir_exists_absolute(carpeta):
		return lista
	for archivo: String in DirAccess.get_files_at(carpeta):
		var nombre: String = archivo.trim_suffix(SUFIJO_REMAP)
		if not nombre.ends_with(EXTENSION):
			continue
		var datos := ResourceLoader.load(carpeta + nombre) as DatosEventoFestivo
		if datos != null:
			lista.append(datos)
	lista.sort_custom(_antes_en_el_calendario)
	return lista


static func buscar(id: StringName, carpeta: String = CARPETA) -> DatosEventoFestivo:
	for datos: DatosEventoFestivo in cargar_todos(carpeta):
		if datos.id == id:
			return datos
	return null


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
