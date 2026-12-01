extends GutTest

var _lulo: DatosCultivo


func before_each() -> void:
	_lulo = load("res://datos/cultivos/lulo.tres") as DatosCultivo


func _dias_cuidados(parcela: Parcela, dias: int) -> void:
	for i in dias:
		ParcelaDePrueba.cuidar_un_dia(parcela)


func test_sin_riego_no_crece_y_la_planta_pierde_salud() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	parcela.nutrientes = 1.0
	parcela.avanzar_dia()
	assert_eq(parcela.planta.indice_etapa, 0)
	assert_eq(parcela.planta.dias_en_etapa, 0)
	assert_lt(parcela.planta.salud, _lulo.reglas_salud.salud_maxima)


func test_cumplir_los_dias_de_la_etapa_pasa_a_la_siguiente() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	_dias_cuidados(parcela, _lulo.etapas[0].duracion_dias)
	assert_eq(parcela.planta.indice_etapa, 1)
	assert_eq(parcela.planta.dias_en_etapa, 0)


func test_ciclo_completo_en_la_parcela_con_los_dias_de_los_datos() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	var total: int = ParcelaDePrueba.dias_hasta_madurar()
	for dia in total:
		assert_false(parcela.puede_cosechar(), "no debe estar lista antes del día %d" % total)
		ParcelaDePrueba.cuidar_un_dia(parcela)
	assert_true(parcela.puede_cosechar())
	assert_eq(parcela.planta.estado, Planta.Estado.SANA)


func test_la_planta_descuidada_muere_y_el_suelo_queda_con_la_planta_muerta() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	var tope: int = 100
	while parcela.planta.estado != Planta.Estado.MUERTA and tope > 0:
		parcela.avanzar_dia()
		tope -= 1
	assert_eq(parcela.planta.estado, Planta.Estado.MUERTA)
	assert_false(parcela.puede_cosechar())


func test_dos_parcelas_con_plantas_son_independientes() -> void:
	var cuidada := ParcelaDePrueba.sembrada()
	var descuidada := ParcelaDePrueba.sembrada()
	_dias_cuidados(cuidada, 3)
	for i in 3:
		descuidada.avanzar_dia()
	assert_eq(cuidada.planta.salud, _lulo.reglas_salud.salud_maxima)
	assert_lt(descuidada.planta.salud, _lulo.reglas_salud.salud_maxima)
	assert_eq(cuidada.planta.edad_dias, 3)
	assert_ne(cuidada.planta, descuidada.planta)
	assert_ne(cuidada.agua, descuidada.agua)
