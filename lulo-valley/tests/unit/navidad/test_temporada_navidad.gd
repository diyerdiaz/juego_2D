extends GutTest


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func _fecha(mes: int, dia: int) -> Dictionary:
	return {"year": 2026, "month": mes, "day": dia}


func test_el_primero_de_diciembre_esta_activa() -> void:
	assert_true(TemporadaNavidad.esta_activa(_fecha(12, 1)))


func test_el_seis_de_enero_sigue_activa() -> void:
	assert_true(TemporadaNavidad.esta_activa(_fecha(1, 6)))


func test_el_siete_de_enero_ya_no_esta_activa() -> void:
	assert_false(TemporadaNavidad.esta_activa(_fecha(1, 7)))


func test_en_julio_no_esta_activa() -> void:
	assert_false(TemporadaNavidad.esta_activa(_fecha(7, 15)))


func test_el_treinta_de_noviembre_no_esta_activa() -> void:
	assert_false(TemporadaNavidad.esta_activa(_fecha(11, 30)))


func test_el_dia_de_navidad_y_fin_de_ano_estan_activos() -> void:
	assert_true(TemporadaNavidad.esta_activa(_fecha(12, 25)))
	assert_true(TemporadaNavidad.esta_activa(_fecha(12, 31)))
	assert_true(TemporadaNavidad.esta_activa(_fecha(1, 1)))


func test_modo_activada_ignora_la_fecha() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	assert_true(TemporadaNavidad.esta_activa(_fecha(7, 15)))


func test_modo_desactivada_ignora_la_fecha() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	assert_false(TemporadaNavidad.esta_activa(_fecha(12, 25)))


func test_fecha_o_sistema_devuelve_la_fecha_dada() -> void:
	assert_eq(TemporadaNavidad.fecha_o_sistema(_fecha(3, 9)), _fecha(3, 9))


func test_fecha_o_sistema_sin_argumento_trae_la_del_sistema() -> void:
	var fecha: Dictionary = TemporadaNavidad.fecha_o_sistema()
	assert_true(fecha.has("month") and fecha.has("day"))


func test_los_modos_forzados_se_consultan_por_separado() -> void:
	assert_false(TemporadaNavidad.forzada())
	assert_false(TemporadaNavidad.suprimida())
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	assert_true(TemporadaNavidad.forzada())
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	assert_true(TemporadaNavidad.suprimida())
