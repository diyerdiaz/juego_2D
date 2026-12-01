extends GutTest

var _lulo: DatosCultivo
var _parcela: Parcela


func before_each() -> void:
	_lulo = load("res://datos/cultivos/lulo.tres") as DatosCultivo
	_parcela = Parcela.new()


func test_regar_sin_preparar_es_invalido() -> void:
	assert_false(_parcela.regar())
	assert_eq(_parcela.agua, 0.0)


func test_regar_pone_el_agua_al_maximo() -> void:
	_parcela.preparar()
	assert_true(_parcela.regar())
	assert_eq(_parcela.agua, 1.0)
	assert_true(_parcela.esta_humeda())


func test_regar_con_el_agua_llena_es_invalido() -> void:
	_parcela.preparar()
	_parcela.regar()
	assert_false(_parcela.regar())


func test_regar_es_valido_con_planta_de_cualquier_etapa() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	for indice in _lulo.etapas.size():
		parcela.planta.indice_etapa = indice
		parcela.agua = 0.0
		assert_true(parcela.regar(), "regar en etapa %d" % indice)


func test_abonar_sube_los_nutrientes_sin_pasar_de_uno() -> void:
	_parcela.preparar()
	_parcela.nutrientes = 0.0
	assert_true(_parcela.abonar(0.4))
	assert_almost_eq(_parcela.nutrientes, 0.4, 0.001)
	assert_true(_parcela.abonar(0.9))
	assert_eq(_parcela.nutrientes, 1.0)


func test_abonar_es_invalido_sin_preparar_o_con_nutrientes_llenos() -> void:
	assert_false(_parcela.abonar(0.5))
	_parcela.preparar()
	_parcela.nutrientes = 0.0
	_parcela.abonar(1.0)
	assert_false(_parcela.abonar(0.5))


func test_abonar_una_cantidad_no_positiva_es_invalido() -> void:
	_parcela.preparar()
	_parcela.nutrientes = 0.0
	assert_false(_parcela.abonar(0.0))
	assert_false(_parcela.abonar(-0.5))
	assert_eq(_parcela.nutrientes, 0.0)


func test_la_regla_de_humeda_depende_del_agua_minima_de_la_etapa() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	var minima: float = parcela.planta.etapa().agua_minima_para_crecer
	parcela.agua = minima
	assert_true(parcela.esta_humeda(), "en el mínimo ya está húmeda")
	parcela.agua = minima - 0.01
	assert_false(parcela.esta_humeda(), "por debajo del mínimo está seca")


func test_el_suelo_se_seca_segun_el_consumo_de_la_etapa() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	var etapa: DatosEtapaCultivo = parcela.planta.etapa()
	parcela.regar()
	parcela.nutrientes = 1.0
	parcela.avanzar_dia()
	assert_almost_eq(parcela.agua, 1.0 - etapa.consumo_agua_diario, 0.001)
	assert_almost_eq(parcela.nutrientes, 1.0 - etapa.consumo_nutrientes_diario, 0.001)


func test_el_agua_y_los_nutrientes_nunca_bajan_de_cero() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	parcela.agua = 0.0
	parcela.nutrientes = 0.0
	for i in 5:
		parcela.avanzar_dia()
	assert_eq(parcela.agua, 0.0)
	assert_eq(parcela.nutrientes, 0.0)


func test_sin_planta_el_suelo_no_consume() -> void:
	_parcela.preparar()
	_parcela.regar()
	_parcela.avanzar_dia()
	assert_eq(_parcela.agua, 1.0)
