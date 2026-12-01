extends GutTest

var _selector: SelectorHerramientas


func before_each() -> void:
	var lulo := load("res://datos/cultivos/lulo.tres") as DatosCultivo
	var bolsa := BolsaSemillas.new(lulo, InventarioDePrueba.con_semillas())
	var herramientas: Array[Herramienta] = [Azada.new(), bolsa, Regadera.new()]
	_selector = SelectorHerramientas.new(herramientas)


func test_empieza_en_la_primera() -> void:
	assert_eq(_selector.actual().nombre, "Azada")


func test_seleccionar_por_indice() -> void:
	_selector.seleccionar(2)
	assert_eq(_selector.actual().nombre, "Regadera")


func test_seleccionar_fuera_de_rango_se_ignora() -> void:
	_selector.seleccionar(9)
	_selector.seleccionar(-1)
	assert_eq(_selector.actual().nombre, "Azada")


func test_siguiente_es_circular() -> void:
	_selector.seleccionar(2)
	_selector.siguiente()
	assert_eq(_selector.actual().nombre, "Azada")


func test_anterior_es_circular() -> void:
	_selector.anterior()
	assert_eq(_selector.actual().nombre, "Regadera")


func test_emite_herramienta_cambiada() -> void:
	watch_signals(_selector)
	_selector.siguiente()
	assert_signal_emitted_with_parameters(_selector, "herramienta_cambiada", [_selector.actual()])


func test_seleccionar_la_misma_no_emite() -> void:
	watch_signals(_selector)
	_selector.seleccionar(0)
	assert_signal_not_emitted(_selector, "herramienta_cambiada")


func test_cantidad_es_el_numero_de_herramientas() -> void:
	assert_eq(_selector.cantidad(), 3)


func test_la_fabrica_crea_azada_semillas_regadera_canasta_y_abono() -> void:
	var selector := FabricaSelectorHerramientas.crear(InventarioDePrueba.con_semillas())
	assert_eq(selector.cantidad(), 5)
	assert_eq(selector.actual().nombre, "Azada")
	selector.seleccionar(1)
	assert_string_contains(selector.actual().nombre, "lulo")
	selector.seleccionar(2)
	assert_eq(selector.actual().nombre, "Regadera")
	selector.seleccionar(3)
	assert_eq(selector.actual().nombre, "Canasta")
	assert_true(selector.actual() is Canasta)
	selector.seleccionar(4)
	assert_true(selector.actual() is Abono)
