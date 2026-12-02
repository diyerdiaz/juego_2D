extends GutTest


func _fecha(mes: int, dia: int) -> Dictionary:
	return {"year": 2026, "month": mes, "day": dia}


func test_el_16_de_diciembre_empieza_la_novena() -> void:
	assert_true(TemporadaNovena.es_temporada_novena(_fecha(12, 16)))


func test_el_24_de_diciembre_es_el_ultimo_dia() -> void:
	assert_true(TemporadaNovena.es_temporada_novena(_fecha(12, 24)))


func test_a_mitad_de_la_novena_esta_activa() -> void:
	assert_true(TemporadaNovena.es_temporada_novena(_fecha(12, 20)))


func test_el_15_de_diciembre_aun_no() -> void:
	assert_false(TemporadaNovena.es_temporada_novena(_fecha(12, 15)))


func test_el_25_de_diciembre_ya_termino() -> void:
	assert_false(TemporadaNovena.es_temporada_novena(_fecha(12, 25)))


func test_otros_meses_no_aunque_el_dia_este_en_rango() -> void:
	assert_false(TemporadaNovena.es_temporada_novena(_fecha(11, 20)))
	assert_false(TemporadaNovena.es_temporada_novena(_fecha(1, 20)))


func test_una_fecha_incompleta_no_activa_la_novena() -> void:
	assert_false(TemporadaNovena.es_temporada_novena({}))
	assert_false(TemporadaNovena.es_temporada_novena({"month": 12}))


func test_el_modo_forzado_activa_la_novena_en_cualquier_fecha() -> void:
	assert_true(TemporadaNovena.esta_activa(_fecha(6, 1), true))
	assert_false(TemporadaNovena.esta_activa(_fecha(6, 1), false))
	assert_true(TemporadaNovena.esta_activa(_fecha(12, 18), false))
