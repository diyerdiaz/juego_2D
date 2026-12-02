extends GutTest

const FECHA: Dictionary = {"year": 2027, "month": 1, "day": 1}


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func test_sin_forzar_se_usa_la_fecha_del_sistema() -> void:
	var sistema: Dictionary = Time.get_date_dict_from_system()
	var fecha: Dictionary = TemporadaNavidad.fecha_o_sistema()
	assert_eq(fecha["day"] as int, sistema["day"] as int)
	assert_eq(fecha["month"] as int, sistema["month"] as int)


func test_la_fecha_forzada_manda_sobre_la_del_sistema() -> void:
	TemporadaNavidad.fecha_forzada = FECHA
	assert_eq(TemporadaNavidad.fecha_o_sistema(), FECHA)


func test_una_fecha_explicita_manda_sobre_la_forzada() -> void:
	TemporadaNavidad.fecha_forzada = FECHA
	var explicita: Dictionary = {"year": 2026, "month": 7, "day": 4}
	assert_eq(TemporadaNavidad.fecha_o_sistema(explicita), explicita)


func test_la_navidad_y_la_novena_ven_la_fecha_forzada() -> void:
	TemporadaNavidad.fecha_forzada = {"year": 2026, "month": 12, "day": 20}
	assert_true(TemporadaNavidad.esta_activa())
	assert_true(TemporadaNovena.esta_activa())
	TemporadaNavidad.fecha_forzada = {"year": 2026, "month": 7, "day": 4}
	assert_false(TemporadaNavidad.esta_activa())
	assert_false(TemporadaNovena.esta_activa())
