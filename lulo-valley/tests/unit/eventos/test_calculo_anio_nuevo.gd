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


func test_con_la_fecha_del_sistema_da_el_proximo_primero_de_enero() -> void:
	var hoy: Dictionary = Time.get_date_dict_from_system()
	var evento: DatosEventoFestivo = RegistroEventos.buscar(&"anio_nuevo")
	var proxima: Dictionary = evento.proxima_fecha(hoy)
	var esperado: int = (hoy["year"] as int) + (0 if (hoy["month"] as int) == 1 else 1)
	assert_eq(CalculoAnioNuevo.anio_que_empieza(proxima), esperado)


func test_una_fecha_incompleta_da_cero() -> void:
	assert_eq(CalculoAnioNuevo.anio_que_empieza({}), 0)
