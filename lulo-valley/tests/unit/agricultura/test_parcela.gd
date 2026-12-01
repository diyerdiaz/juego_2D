extends GutTest

var _lulo: DatosCultivo
var _parcela: Parcela


func before_each() -> void:
	_lulo = load("res://datos/cultivos/lulo.tres") as DatosCultivo
	_parcela = Parcela.new()


func _sembrada() -> Parcela:
	var p := Parcela.new()
	p.preparar()
	p.sembrar(_lulo)
	return p


func test_empieza_sin_preparar_y_seca() -> void:
	assert_eq(_parcela.etapa, Parcela.Etapa.SIN_PREPARAR)
	assert_false(_parcela.humeda)
	assert_eq(_parcela.dias_en_etapa, 0)
	assert_null(_parcela.cultivo)


func test_preparar_desde_sin_preparar() -> void:
	assert_true(_parcela.preparar())
	assert_eq(_parcela.etapa, Parcela.Etapa.PREPARADA)


func test_preparar_dos_veces_es_invalido() -> void:
	_parcela.preparar()
	assert_false(_parcela.preparar())
	assert_eq(_parcela.etapa, Parcela.Etapa.PREPARADA)


func test_sembrar_sin_preparar_es_invalido() -> void:
	assert_false(_parcela.sembrar(_lulo))
	assert_eq(_parcela.etapa, Parcela.Etapa.SIN_PREPARAR)
	assert_null(_parcela.cultivo)


func test_sembrar_desde_preparada() -> void:
	_parcela.preparar()
	assert_true(_parcela.sembrar(_lulo))
	assert_eq(_parcela.etapa, Parcela.Etapa.SEMBRADA)
	assert_eq(_parcela.cultivo, _lulo)
	assert_eq(_parcela.dias_en_etapa, 0)


func test_sembrar_dos_veces_es_invalido() -> void:
	var p := _sembrada()
	assert_false(p.sembrar(_lulo))
	assert_eq(p.etapa, Parcela.Etapa.SEMBRADA)


func test_sembrar_sin_cultivo_es_invalido() -> void:
	_parcela.preparar()
	assert_false(_parcela.sembrar(null))
	assert_eq(_parcela.etapa, Parcela.Etapa.PREPARADA)


func test_regar_sin_preparar_es_invalido() -> void:
	assert_false(_parcela.regar())
	assert_false(_parcela.humeda)


func test_regar_preparada_la_humedece() -> void:
	_parcela.preparar()
	assert_true(_parcela.regar())
	assert_true(_parcela.humeda)


func test_regar_dos_veces_el_mismo_dia_es_invalido() -> void:
	_parcela.preparar()
	_parcela.regar()
	assert_false(_parcela.regar())
	assert_true(_parcela.humeda)


func test_regar_es_valido_en_todas_las_etapas_con_cultivo() -> void:
	var p := _sembrada()
	var etapas_vistas: Array[Parcela.Etapa] = []
	for i in 30:
		assert_true(p.regar(), "regar en %s" % p.etapa)
		if not etapas_vistas.has(p.etapa):
			etapas_vistas.append(p.etapa)
		p.avanzar_dia()
	assert_true(p.regar(), "regar en LISTA_PARA_COSECHA")
	assert_eq(p.etapa, Parcela.Etapa.LISTA_PARA_COSECHA)
	assert_eq(etapas_vistas.size(), 6)


func test_sembrar_con_cultivo_de_etapas_incorrectas_es_invalido() -> void:
	var raro := DatosCultivo.new()
	raro.dias_por_etapa = [1, 2]
	_parcela.preparar()
	assert_false(_parcela.sembrar(raro))
	assert_eq(_parcela.etapa, Parcela.Etapa.PREPARADA)
	assert_null(_parcela.cultivo)


func test_avanzar_dia_sin_cambios_no_emite_cambiada() -> void:
	_parcela.preparar()
	watch_signals(_parcela)
	_parcela.avanzar_dia()
	assert_signal_not_emitted(_parcela, "cambiada")
