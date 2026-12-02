extends GutTest


func _fecha(anio: int, mes: int, dia: int) -> Dictionary:
	return {"year": anio, "month": mes, "day": dia}


func test_el_1_de_enero_el_anio_nuevo_es_el_de_esa_fecha() -> void:
	assert_eq(CalculoAnioNuevo.anio_que_empieza(_fecha(2027, 1, 1)), 2027)


func test_en_diciembre_el_anio_nuevo_es_el_siguiente() -> void:
	assert_eq(CalculoAnioNuevo.anio_que_empieza(_fecha(2026, 12, 1)), 2027)
	assert_eq(CalculoAnioNuevo.anio_que_empieza(_fecha(2026, 12, 31)), 2027)


func test_funciona_para_cualquier_anio_sin_depender_de_numeros_fijos() -> void:
	for anio: int in [1999, 2030, 2100, 2999]:
		assert_eq(CalculoAnioNuevo.anio_que_empieza(_fecha(anio, 1, 1)), anio)
		assert_eq(CalculoAnioNuevo.anio_que_empieza(_fecha(anio, 12, 24)), anio + 1)


func test_la_vista_previa_muestra_el_proximo_anio_nuevo_desde_cualquier_dia() -> void:
	var evento: DatosEventoFestivo = RegistroEventos.buscar(&"anio_nuevo")
	var casos: Array[Dictionary] = [
		{"hoy": _fecha(2026, 12, 1), "anio": 2027},
		{"hoy": _fecha(2027, 1, 1), "anio": 2027},
		{"hoy": _fecha(2027, 1, 15), "anio": 2028},
		{"hoy": _fecha(2027, 6, 30), "anio": 2028},
	]
	for caso: Dictionary in casos:
		var proxima: Dictionary = evento.proxima_fecha(caso["hoy"] as Dictionary)
		assert_eq(CalculoAnioNuevo.anio_que_empieza(proxima), caso["anio"] as int)


func test_una_fecha_incompleta_da_cero() -> void:
	assert_eq(CalculoAnioNuevo.anio_que_empieza({}), 0)
