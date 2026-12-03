extends GutTest

const INDICE_NOMBRE: String = "indice_eventos.tres"
const IDS_ESPERADOS: Array[StringName] = [&"novena", &"alborada_diciembre", &"anio_nuevo"]
const CARPETA_FICHAS: String = "res://datos/eventos/"


func _crear_datos(id: StringName, mes: int) -> DatosEventoFestivo:
	var datos := DatosEventoFestivo.new()
	datos.id = id
	datos.nombre = "Prueba %s" % id
	datos.mes = mes
	datos.dia = 1
	datos.hora_inicio_juego = 20 * 60
	datos.nodo_residente = &"Algo"
	return datos


func _indice_con(fichas: Array[DatosEventoFestivo]) -> IndiceEventos:
	var indice := IndiceEventos.new()
	indice.eventos = fichas
	return indice


func _fichas_en_la_carpeta() -> PackedStringArray:
	var rutas: PackedStringArray = []
	for archivo: String in DirAccess.get_files_at(CARPETA_FICHAS):
		var nombre: String = RegistroEventos.nombre_de_ficha(archivo)
		if nombre.ends_with(RegistroEventos.EXTENSION) and nombre != INDICE_NOMBRE:
			rutas.append(CARPETA_FICHAS + nombre)
	return rutas


func _ids(lista: Array[DatosEventoFestivo]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for datos: DatosEventoFestivo in lista:
		ids.append(datos.id)
	return ids


func test_carga_todos_los_eventos_de_la_carpeta_de_datos() -> void:
	var ids: Array[StringName] = _ids(RegistroEventos.cargar_todos())
	for esperado: StringName in IDS_ESPERADOS:
		assert_has(ids, esperado)


func test_todos_los_eventos_del_registro_son_validos() -> void:
	for datos: DatosEventoFestivo in RegistroEventos.cargar_todos():
		assert_true(datos.es_valido(), "evento inválido: %s" % datos.id)
	assert_eq(RegistroEventos.errores(RegistroEventos.cargar_todos()).size(), 0)


func test_los_ids_son_unicos() -> void:
	var ids: Array[StringName] = _ids(RegistroEventos.cargar_todos())
	for id: StringName in ids:
		assert_eq(ids.count(id), 1, "id repetido: %s" % id)


func test_cada_escena_de_evento_es_un_evento_festivo() -> void:
	for datos: DatosEventoFestivo in RegistroEventos.cargar_todos():
		if datos.es_residente():
			continue
		var evento := datos.escena.instantiate() as EventoFestivo
		assert_not_null(evento, "la escena de %s no es un EventoFestivo" % datos.id)
		if evento != null:
			evento.free()


func test_el_indice_incluye_todas_las_fichas_de_la_carpeta() -> void:
	var indice := load(RegistroEventos.INDICE) as IndiceEventos
	assert_not_null(indice, "falta %s" % RegistroEventos.INDICE)
	if indice == null:
		return
	var rutas_indexadas: PackedStringArray = []
	for ficha: DatosEventoFestivo in indice.eventos:
		rutas_indexadas.append(ficha.resource_path)
	for ruta: String in _fichas_en_la_carpeta():
		assert_has(
			rutas_indexadas,
			ruta,
			"'%s' no está en datos/eventos/indice_eventos.tres: añádelo al índice" % ruta
		)


func test_el_indice_no_referencia_fichas_que_no_esten_en_la_carpeta() -> void:
	var indice := load(RegistroEventos.INDICE) as IndiceEventos
	assert_not_null(indice)
	if indice == null:
		return
	var rutas: PackedStringArray = _fichas_en_la_carpeta()
	for ficha: DatosEventoFestivo in indice.eventos:
		assert_has(rutas, ficha.resource_path, "índice con ficha ajena a la carpeta")


func test_un_evento_nuevo_solo_necesita_estar_en_el_indice() -> void:
	var indice: IndiceEventos = _indice_con(
		[_crear_datos(&"prueba_a", 3), _crear_datos(&"prueba_b", 5)] as Array[DatosEventoFestivo]
	)
	var ids: Array[StringName] = _ids(RegistroEventos.cargar_todos(indice))
	assert_eq(ids.size(), 2)
	assert_has(ids, &"prueba_a")
	assert_has(ids, &"prueba_b")


func test_un_indice_vacio_da_lista_vacia() -> void:
	assert_eq(RegistroEventos.cargar_todos(IndiceEventos.new()).size(), 0)


func test_el_registro_se_ordena_por_fecha_del_calendario() -> void:
	var indice: IndiceEventos = _indice_con(
		[_crear_datos(&"mayo", 5), _crear_datos(&"marzo", 3)] as Array[DatosEventoFestivo]
	)
	assert_eq(_ids(RegistroEventos.cargar_todos(indice)), [&"marzo", &"mayo"])


func test_el_nombre_de_ficha_ignora_el_sufijo_remap_de_la_exportacion() -> void:
	assert_eq(RegistroEventos.nombre_de_ficha("novena.tres.remap"), "novena.tres")
	assert_eq(RegistroEventos.nombre_de_ficha("novena.tres"), "novena.tres")


func test_los_errores_detectan_ids_repetidos_y_eventos_invalidos() -> void:
	var a := DatosEventoFestivo.new()
	var b := DatosEventoFestivo.new()
	var errores: PackedStringArray = RegistroEventos.errores([a, b] as Array[DatosEventoFestivo])
	assert_gt(errores.size(), 0)


func test_cada_evento_tiene_una_descripcion_corta_para_el_cartel() -> void:
	for datos: DatosEventoFestivo in RegistroEventos.cargar_todos():
		assert_false(datos.descripcion.is_empty(), "falta la descripción de %s" % datos.id)
		assert_lte(datos.descripcion.length(), 220, "descripción muy larga: %s" % datos.id)


func test_cada_evento_dice_su_fecha_en_el_cartel() -> void:
	var esperadas: Dictionary = {
		&"alborada_diciembre": "1 de diciembre",
		&"velitas": "7 de diciembre",
		&"novena": "16 al 24 de diciembre",
		&"novena_jose_maria": "16 de diciembre",
		&"nochebuena": "24 de diciembre",
		&"anio_nuevo": "1 de enero",
	}
	for id: StringName in esperadas:
		assert_eq(
			RegistroEventos.buscar(id).texto_fecha(), esperadas[id] as String, "fecha de %s" % id
		)


func test_buscar_devuelve_el_evento_por_id() -> void:
	var novena: DatosEventoFestivo = RegistroEventos.buscar(&"novena")
	assert_not_null(novena)
	assert_eq(novena.id, &"novena")
	assert_null(RegistroEventos.buscar(&"no_existe"))


func test_la_novena_dura_del_16_al_24_de_diciembre_de_noche() -> void:
	var novena: DatosEventoFestivo = RegistroEventos.buscar(&"novena")
	assert_eq(novena.mes, 12)
	assert_eq(novena.dia, 16)
	assert_eq(novena.dia_fin, 24)
	assert_eq(novena.hora_inicio_juego, 20 * 60)


func test_la_alborada_es_el_1_de_diciembre_a_las_20() -> void:
	var alborada: DatosEventoFestivo = RegistroEventos.buscar(&"alborada_diciembre")
	assert_eq([alborada.mes, alborada.dia], [12, 1])
	assert_eq(alborada.hora_inicio_juego, 20 * 60)


func test_el_anio_nuevo_es_el_1_de_enero_a_las_00_del_dia_de_juego() -> void:
	var anio_nuevo: DatosEventoFestivo = RegistroEventos.buscar(&"anio_nuevo")
	assert_eq([anio_nuevo.mes, anio_nuevo.dia], [1, 1])
	assert_eq(anio_nuevo.hora_inicio_juego, 24 * 60)
