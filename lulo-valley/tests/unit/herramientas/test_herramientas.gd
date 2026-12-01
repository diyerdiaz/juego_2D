extends GutTest

const ABONO: DatosAbono = preload("res://datos/items/abono.tres")

var _lulo: DatosCultivo
var _parcela: Parcela
var _inventario: Inventario


func before_each() -> void:
	_lulo = load("res://datos/cultivos/lulo.tres") as DatosCultivo
	_parcela = Parcela.new()
	_inventario = InventarioDePrueba.con_semillas()


func test_azada_prepara() -> void:
	var azada := Azada.new()
	assert_eq(azada.nombre, "Azada")
	assert_true(azada.usar(_parcela))
	assert_eq(_parcela.suelo, Parcela.Suelo.PREPARADA)
	assert_false(azada.usar(_parcela))


func test_bolsa_semillas_siembra_y_descuenta_una_semilla() -> void:
	var bolsa := BolsaSemillas.new(_lulo, _inventario)
	assert_string_contains(bolsa.nombre, "lulo")
	assert_false(bolsa.usar(_parcela), "sin preparar no se puede sembrar")
	assert_eq(_inventario.cantidad_de(_lulo.item_semilla), 10, "no descuenta si no siembra")
	_parcela.preparar()
	assert_true(bolsa.usar(_parcela))
	assert_not_null(_parcela.planta)
	assert_eq(_parcela.cultivo, _lulo)
	assert_eq(_inventario.cantidad_de(_lulo.item_semilla), 9)


func test_bolsa_semillas_sin_semillas_no_siembra_ni_toca_la_parcela() -> void:
	var bolsa := BolsaSemillas.new(_lulo, Inventario.new())
	_parcela.preparar()
	assert_false(bolsa.usar(_parcela))
	assert_eq(_parcela.suelo, Parcela.Suelo.PREPARADA)
	assert_null(_parcela.cultivo)


func test_bolsa_semillas_no_descuenta_si_la_parcela_ya_esta_sembrada() -> void:
	var bolsa := BolsaSemillas.new(_lulo, _inventario)
	_parcela.preparar()
	bolsa.usar(_parcela)
	assert_false(bolsa.usar(_parcela))
	assert_eq(_inventario.cantidad_de(_lulo.item_semilla), 9)


func test_bolsa_semillas_agotada_tras_gastar_todas() -> void:
	var bolsa := BolsaSemillas.new(_lulo, InventarioDePrueba.con_semillas(1))
	_parcela.preparar()
	assert_true(bolsa.usar(_parcela))
	var otra := Parcela.new()
	otra.preparar()
	assert_false(bolsa.usar(otra))
	assert_null(otra.planta)


func test_regadera_riega() -> void:
	var regadera := Regadera.new()
	assert_eq(regadera.nombre, "Regadera")
	assert_false(regadera.usar(_parcela))
	_parcela.preparar()
	assert_true(regadera.usar(_parcela))
	assert_true(_parcela.esta_humeda())
	assert_false(regadera.usar(_parcela))


func test_herramienta_base_no_hace_nada() -> void:
	var base := Herramienta.new()
	assert_false(base.usar(_parcela))


func _parcela_madura() -> Parcela:
	return ParcelaDePrueba.madura(_lulo)


func test_canasta_cosecha_y_agrega_al_inventario() -> void:
	var canasta := Canasta.new(_inventario)
	var madura := _parcela_madura()
	assert_eq(canasta.nombre, "Canasta")
	assert_true(canasta.usar(madura))
	assert_eq(_inventario.cantidad_de(_lulo.item_cosecha), 3)
	assert_eq(madura.planta.indice_etapa, _lulo.indice_etapa_tras_cosecha)


func test_canasta_no_hace_nada_si_la_parcela_no_esta_madura() -> void:
	var canasta := Canasta.new(_inventario)
	assert_false(canasta.usar(_parcela))
	assert_eq(_inventario.cantidad_de(_lulo.item_cosecha), 0)


func test_canasta_con_inventario_lleno_no_cosecha() -> void:
	var lleno := Inventario.new(1)
	lleno.agregar(_lulo.item_semilla, 1)
	var canasta := Canasta.new(lleno)
	var madura := _parcela_madura()
	assert_false(canasta.usar(madura))
	assert_true(madura.puede_cosechar(), "la planta conserva el fruto")
	assert_eq(lleno.cantidad_de(_lulo.item_cosecha), 0)


func test_canasta_cosecha_si_cabe_en_una_pila_existente() -> void:
	var casi_lleno := Inventario.new(1)
	casi_lleno.agregar(_lulo.item_cosecha, 96)
	var canasta := Canasta.new(casi_lleno)
	assert_true(canasta.usar(_parcela_madura()))
	assert_eq(casi_lleno.cantidad_de(_lulo.item_cosecha), 99)


func test_todas_las_herramientas_tienen_icono() -> void:
	var herramientas: Array[Herramienta] = [
		Azada.new(),
		BolsaSemillas.new(_lulo, _inventario),
		Regadera.new(),
		Canasta.new(_inventario),
		Abono.new(_inventario, ABONO),
	]
	for herramienta in herramientas:
		assert_not_null(herramienta.icono, herramienta.nombre)
