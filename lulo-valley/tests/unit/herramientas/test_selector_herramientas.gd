extends GutTest

var _selector: SelectorHerramientas


func before_each() -> void:
	var lulo := load("res://datos/cultivos/lulo.tres") as DatosCultivo
	var herramientas: Array[Herramienta] = [Azada.new(), BolsaSemillas.new(lulo), Regadera.new()]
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
