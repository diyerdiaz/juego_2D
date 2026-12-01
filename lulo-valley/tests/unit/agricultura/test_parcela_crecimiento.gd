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


func _regar_y_avanzar(p: Parcela) -> void:
	p.regar()
	p.avanzar_dia()


func test_avanzar_dia_siempre_deja_seca() -> void:
	_parcela.preparar()
	_parcela.regar()
	_parcela.avanzar_dia()
	assert_false(_parcela.humeda)


func test_sin_riego_no_crece() -> void:
	var p := _sembrada()
	for i in 10:
		p.avanzar_dia()
	assert_eq(p.etapa, Parcela.Etapa.SEMBRADA)
	assert_eq(p.dias_en_etapa, 0)


func test_regada_sin_cultivo_no_acumula_dias() -> void:
	_parcela.preparar()
	_parcela.regar()
	_parcela.avanzar_dia()
	assert_eq(_parcela.etapa, Parcela.Etapa.PREPARADA)
	assert_eq(_parcela.dias_en_etapa, 0)


func test_cumplir_los_dias_de_la_etapa_pasa_a_la_siguiente() -> void:
	var p := _sembrada()
	_regar_y_avanzar(p)
	assert_eq(p.etapa, Parcela.Etapa.GERMINACION)
	assert_eq(p.dias_en_etapa, 0)


func test_dias_parciales_se_acumulan() -> void:
	var p := _sembrada()
	_regar_y_avanzar(p)
	_regar_y_avanzar(p)
	assert_eq(p.etapa, Parcela.Etapa.GERMINACION)
	assert_eq(p.dias_en_etapa, 1)


func test_ciclo_completo_con_los_dias_de_lulo() -> void:
	var p := _sembrada()
	var total: int = 0
	for dias in _lulo.dias_por_etapa:
		total += dias
	for i in total:
		assert_ne(p.etapa, Parcela.Etapa.LISTA_PARA_COSECHA)
		_regar_y_avanzar(p)
	assert_eq(p.etapa, Parcela.Etapa.LISTA_PARA_COSECHA)


func test_lista_para_cosecha_es_etapa_final() -> void:
	var p := _sembrada()
	for i in 30:
		_regar_y_avanzar(p)
	assert_eq(p.etapa, Parcela.Etapa.LISTA_PARA_COSECHA)
	assert_eq(p.dias_en_etapa, 0)


func test_cambiada_se_emite_en_acciones_validas() -> void:
	watch_signals(_parcela)
	_parcela.preparar()
	_parcela.sembrar(_lulo)
	_parcela.regar()
	_parcela.avanzar_dia()
	assert_signal_emit_count(_parcela, "cambiada", 4)


func test_cambiada_no_se_emite_en_acciones_invalidas() -> void:
	watch_signals(_parcela)
	_parcela.regar()
	_parcela.sembrar(_lulo)
	assert_signal_not_emitted(_parcela, "cambiada")
