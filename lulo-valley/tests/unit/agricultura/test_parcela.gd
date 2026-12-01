extends GutTest

var _lulo: DatosCultivo
var _parcela: Parcela


func before_each() -> void:
	_lulo = load("res://datos/cultivos/lulo.tres") as DatosCultivo
	_parcela = Parcela.new()


func test_empieza_sin_preparar_sin_agua_ni_nutrientes_y_sin_planta() -> void:
	assert_eq(_parcela.suelo, Parcela.Suelo.SIN_PREPARAR)
	assert_eq(_parcela.agua, 0.0)
	assert_eq(_parcela.nutrientes, 0.0)
	assert_null(_parcela.planta)
	assert_null(_parcela.cultivo)
	assert_false(_parcela.esta_humeda())


func test_preparar_desde_sin_preparar() -> void:
	assert_true(_parcela.preparar())
	assert_eq(_parcela.suelo, Parcela.Suelo.PREPARADA)


func test_preparar_dos_veces_es_invalido() -> void:
	_parcela.preparar()
	assert_false(_parcela.preparar())
	assert_eq(_parcela.suelo, Parcela.Suelo.PREPARADA)


func test_sembrar_sin_preparar_es_invalido() -> void:
	assert_false(_parcela.sembrar(_lulo))
	assert_null(_parcela.planta)


func test_sembrar_desde_preparada_crea_la_planta() -> void:
	_parcela.preparar()
	assert_true(_parcela.sembrar(_lulo))
	assert_not_null(_parcela.planta)
	assert_eq(_parcela.cultivo, _lulo)
	assert_eq(_parcela.planta.indice_etapa, 0)
	assert_eq(_parcela.planta.estado, Planta.Estado.SANA)


func test_sembrar_dos_veces_es_invalido() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	var primera: Planta = parcela.planta
	assert_false(parcela.sembrar(_lulo))
	assert_eq(parcela.planta, primera)


func test_sembrar_sin_cultivo_es_invalido() -> void:
	_parcela.preparar()
	assert_false(_parcela.sembrar(null))
	assert_null(_parcela.planta)


func test_sembrar_un_cultivo_invalido_es_invalido() -> void:
	_parcela.preparar()
	assert_false(_parcela.sembrar(DatosCultivo.new()))
	assert_null(_parcela.planta)


func test_avanzar_dia_sin_cambios_no_emite_cambiada() -> void:
	_parcela.preparar()
	watch_signals(_parcela)
	_parcela.avanzar_dia()
	assert_signal_not_emitted(_parcela, "cambiada")


func test_cambiada_se_emite_en_acciones_validas() -> void:
	watch_signals(_parcela)
	_parcela.preparar()
	_parcela.sembrar(_lulo)
	_parcela.regar()
	_parcela.abonar(0.5)
	_parcela.avanzar_dia()
	assert_signal_emit_count(_parcela, "cambiada", 5)


func test_cambiada_no_se_emite_en_acciones_invalidas() -> void:
	watch_signals(_parcela)
	_parcela.regar()
	_parcela.abonar(0.5)
	_parcela.sembrar(_lulo)
	assert_signal_not_emitted(_parcela, "cambiada")
