extends GutTest

var _lulo: DatosCultivo
var _parcela: Parcela


func before_each() -> void:
	_lulo = load("res://datos/cultivos/lulo.tres") as DatosCultivo
	_parcela = Parcela.new()


func test_azada_prepara() -> void:
	var azada := Azada.new()
	assert_eq(azada.nombre, "Azada")
	assert_true(azada.usar(_parcela))
	assert_eq(_parcela.etapa, Parcela.Etapa.PREPARADA)
	assert_false(azada.usar(_parcela))


func test_bolsa_semillas_siembra() -> void:
	var bolsa := BolsaSemillas.new(_lulo)
	assert_string_contains(bolsa.nombre, "lulo")
	assert_false(bolsa.usar(_parcela), "sin preparar no se puede sembrar")
	_parcela.preparar()
	assert_true(bolsa.usar(_parcela))
	assert_eq(_parcela.etapa, Parcela.Etapa.SEMBRADA)
	assert_eq(_parcela.cultivo, _lulo)


func test_regadera_riega() -> void:
	var regadera := Regadera.new()
	assert_eq(regadera.nombre, "Regadera")
	assert_false(regadera.usar(_parcela))
	_parcela.preparar()
	assert_true(regadera.usar(_parcela))
	assert_true(_parcela.humeda)
	assert_false(regadera.usar(_parcela))


func test_herramienta_base_no_hace_nada() -> void:
	var base := Herramienta.new()
	assert_false(base.usar(_parcela))
