extends GutTest

var _lulo: DatosCultivo


func before_each() -> void:
	_lulo = load("res://datos/cultivos/lulo.tres") as DatosCultivo


func _madura_por_crecimiento() -> Parcela:
	var parcela := ParcelaDePrueba.sembrada()
	var dias: int = ParcelaDePrueba.dias_hasta_madurar()
	for i in dias:
		ParcelaDePrueba.cuidar_un_dia(parcela)
	return parcela


func test_cosechar_en_maduracion_devuelve_el_rendimiento() -> void:
	var parcela := _madura_por_crecimiento()
	assert_true(parcela.puede_cosechar())
	assert_eq(parcela.cosechar(), _lulo.rendimiento)


func test_tras_cosechar_vuelve_a_la_etapa_de_los_datos_con_dias_en_cero() -> void:
	var parcela := _madura_por_crecimiento()
	parcela.cosechar()
	assert_eq(parcela.planta.indice_etapa, _lulo.indice_etapa_tras_cosecha)
	assert_eq(parcela.planta.dias_en_etapa, 0)
	assert_eq(parcela.cultivo, _lulo, "la planta sigue en la parcela")
	assert_false(parcela.puede_cosechar())


func test_cosechar_sin_madurar_devuelve_0_y_no_cambia_nada() -> void:
	var inmaduras: Array[int] = []
	for indice in _lulo.etapas.size() - 1:
		inmaduras.append(indice)
	for indice in inmaduras:
		var parcela := ParcelaDePrueba.sembrada()
		parcela.planta.indice_etapa = indice
		parcela.planta.dias_en_etapa = 1
		watch_signals(parcela)
		assert_false(parcela.puede_cosechar())
		assert_eq(parcela.cosechar(), 0)
		assert_eq(parcela.planta.indice_etapa, indice)
		assert_eq(parcela.planta.dias_en_etapa, 1)
		assert_signal_not_emitted(parcela, "cambiada")


func test_cosechar_sin_planta_devuelve_0() -> void:
	var parcela := Parcela.new()
	watch_signals(parcela)
	assert_eq(parcela.cosechar(), 0)
	assert_signal_not_emitted(parcela, "cosechada")


func test_cosechar_emite_cambiada_una_vez() -> void:
	var parcela := ParcelaDePrueba.madura()
	watch_signals(parcela)
	parcela.cosechar()
	assert_signal_emit_count(parcela, "cambiada", 1)


func test_cosechar_emite_cosechada_con_el_cultivo_y_la_cantidad() -> void:
	var parcela := ParcelaDePrueba.madura()
	watch_signals(parcela)
	parcela.cosechar()
	assert_signal_emitted_with_parameters(parcela, "cosechada", [_lulo, _lulo.rendimiento])


func test_la_planta_vuelve_a_dar_fruto_con_cuidado() -> void:
	var parcela := ParcelaDePrueba.madura()
	parcela.cosechar()
	var total: int = ParcelaDePrueba.dias_hasta_madurar(_lulo, _lulo.indice_etapa_tras_cosecha)
	for i in total:
		assert_false(parcela.puede_cosechar())
		ParcelaDePrueba.cuidar_un_dia(parcela)
	assert_eq(parcela.cosechar(), _lulo.rendimiento, "segunda cosecha")


func test_sin_cuidado_no_vuelve_a_dar_fruto() -> void:
	var parcela := ParcelaDePrueba.madura()
	parcela.cosechar()
	for i in ParcelaDePrueba.dias_hasta_madurar(_lulo, _lulo.indice_etapa_tras_cosecha) + 1:
		parcela.avanzar_dia()
	assert_false(parcela.puede_cosechar())
	assert_eq(parcela.planta.indice_etapa, _lulo.indice_etapa_tras_cosecha)


func test_una_planta_muerta_no_se_cosecha() -> void:
	var parcela := ParcelaDePrueba.madura()
	parcela.planta.estado = Planta.Estado.MUERTA
	parcela.planta.salud = Planta.SALUD_MINIMA
	watch_signals(parcela)
	assert_false(parcela.puede_cosechar())
	assert_eq(parcela.cosechar(), 0)
	assert_signal_not_emitted(parcela, "cosechada")


func test_la_azada_limpia_la_planta_muerta_y_deja_la_parcela_preparada() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	parcela.planta.estado = Planta.Estado.MUERTA
	parcela.planta.salud = 0.0
	watch_signals(parcela)
	assert_true(Azada.new().usar(parcela))
	assert_null(parcela.planta)
	assert_eq(parcela.suelo, Parcela.Suelo.PREPARADA)
	assert_signal_emit_count(parcela, "cambiada", 1)
	assert_true(parcela.sembrar(_lulo), "se puede sembrar de nuevo")


func test_la_azada_no_toca_una_planta_viva() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	var planta: Planta = parcela.planta
	assert_false(Azada.new().usar(parcela))
	assert_eq(parcela.planta, planta)


func test_no_se_siembra_sobre_una_planta_muerta_sin_limpiar() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	parcela.planta.estado = Planta.Estado.MUERTA
	assert_false(parcela.sembrar(_lulo))
