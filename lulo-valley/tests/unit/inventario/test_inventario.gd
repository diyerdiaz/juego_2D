extends GutTest

var _lulo: DatosItem
var _semilla: DatosItem
var _inventario: Inventario


func _crear_item(id: String, max_pila: int = 99) -> DatosItem:
	var item := DatosItem.new()
	item.id = id
	item.nombre = id
	item.max_pila = max_pila
	return item


func before_each() -> void:
	_lulo = _crear_item("lulo")
	_semilla = _crear_item("semilla_lulo", 10)
	_inventario = Inventario.new()


func test_por_defecto_tiene_12_espacios_vacios() -> void:
	assert_eq(_inventario.cantidad_espacios(), 12)
	for i in 12:
		assert_null(_inventario.espacio(i))


func test_el_numero_de_espacios_se_inyecta_por_constructor() -> void:
	assert_eq(Inventario.new(3).cantidad_espacios(), 3)


func test_agregar_coloca_el_item_en_el_primer_espacio() -> void:
	assert_eq(_inventario.agregar(_lulo, 3), 0)
	assert_eq(_inventario.cantidad_de(_lulo), 3)
	assert_eq(_inventario.espacio(0).item, _lulo)
	assert_eq(_inventario.espacio(0).cantidad, 3)


func test_agregar_apila_en_la_pila_existente() -> void:
	_inventario.agregar(_lulo, 3)
	_inventario.agregar(_lulo, 2)
	assert_eq(_inventario.espacio(0).cantidad, 5)
	assert_null(_inventario.espacio(1))


func test_respeta_el_limite_de_la_pila_y_abre_otra() -> void:
	assert_eq(_inventario.agregar(_semilla, 25), 0)
	assert_eq(_inventario.espacio(0).cantidad, 10)
	assert_eq(_inventario.espacio(1).cantidad, 10)
	assert_eq(_inventario.espacio(2).cantidad, 5)
	assert_eq(_inventario.cantidad_de(_semilla), 25)


func test_primero_llena_las_pilas_existentes_y_luego_los_vacios() -> void:
	_inventario.agregar(_semilla, 4)
	_inventario.agregar(_lulo, 1)
	_inventario.agregar(_semilla, 8)
	assert_eq(_inventario.espacio(0).cantidad, 10)
	assert_eq(_inventario.espacio(1).item, _lulo)
	assert_eq(_inventario.espacio(2).item, _semilla)
	assert_eq(_inventario.espacio(2).cantidad, 2)


func test_devuelve_lo_que_no_cupo_cuando_esta_lleno() -> void:
	var pequeno := Inventario.new(2)
	assert_eq(pequeno.agregar(_semilla, 25), 5)
	assert_eq(pequeno.cantidad_de(_semilla), 20)


func test_inventario_lleno_no_acepta_items_nuevos() -> void:
	var pequeno := Inventario.new(1)
	pequeno.agregar(_semilla, 1)
	assert_eq(pequeno.agregar(_lulo, 4), 4)
	assert_eq(pequeno.cantidad_de(_lulo), 0)


func test_puede_agregar_no_modifica_el_inventario() -> void:
	var pequeno := Inventario.new(1)
	assert_true(pequeno.puede_agregar(_semilla, 10))
	assert_false(pequeno.puede_agregar(_semilla, 11))
	assert_eq(pequeno.cantidad_de(_semilla), 0)


func test_puede_agregar_cuenta_el_hueco_de_las_pilas_parciales() -> void:
	var pequeno := Inventario.new(1)
	pequeno.agregar(_semilla, 7)
	assert_true(pequeno.puede_agregar(_semilla, 3))
	assert_false(pequeno.puede_agregar(_semilla, 4))
	assert_false(pequeno.puede_agregar(_lulo, 1))


func test_quitar_descuenta_de_la_pila() -> void:
	_inventario.agregar(_lulo, 5)
	assert_true(_inventario.quitar(_lulo, 2))
	assert_eq(_inventario.cantidad_de(_lulo), 3)


func test_quitar_vacia_el_espacio_cuando_la_pila_llega_a_cero() -> void:
	_inventario.agregar(_lulo, 2)
	assert_true(_inventario.quitar(_lulo, 2))
	assert_null(_inventario.espacio(0))


func test_quitar_es_todo_o_nada() -> void:
	_inventario.agregar(_lulo, 2)
	assert_false(_inventario.quitar(_lulo, 3))
	assert_eq(_inventario.cantidad_de(_lulo), 2)


func test_quitar_toma_de_varias_pilas() -> void:
	_inventario.agregar(_semilla, 15)
	assert_true(_inventario.quitar(_semilla, 12))
	assert_eq(_inventario.cantidad_de(_semilla), 3)


func test_compara_los_items_por_id_no_por_instancia() -> void:
	var otro_lulo := _crear_item("lulo")
	_inventario.agregar(_lulo, 2)
	_inventario.agregar(otro_lulo, 1)
	assert_eq(_inventario.cantidad_de(_lulo), 3)
	assert_eq(_inventario.cantidad_de(otro_lulo), 3)
	assert_null(_inventario.espacio(1))


func test_cantidades_no_positivas_no_hacen_nada() -> void:
	assert_eq(_inventario.agregar(_lulo, 0), 0)
	assert_false(_inventario.quitar(_lulo, 0))
	assert_true(_inventario.puede_agregar(_lulo, 0))
	assert_null(_inventario.espacio(0))


func test_espacio_fuera_de_rango_devuelve_null() -> void:
	assert_null(_inventario.espacio(-1))
	assert_null(_inventario.espacio(99))


func test_emite_cambiado_al_agregar_y_quitar() -> void:
	watch_signals(_inventario)
	_inventario.agregar(_lulo, 2)
	assert_signal_emit_count(_inventario, "cambiado", 1)
	_inventario.quitar(_lulo, 1)
	assert_signal_emit_count(_inventario, "cambiado", 2)


func test_no_emite_cambiado_si_no_cambia_nada() -> void:
	var pequeno := Inventario.new(1)
	pequeno.agregar(_semilla, 10)
	watch_signals(pequeno)
	pequeno.agregar(_semilla, 1)
	pequeno.quitar(_lulo, 1)
	assert_signal_not_emitted(pequeno, "cambiado")


func test_rechaza_items_con_pila_maxima_menor_que_1() -> void:
	var invalido := _crear_item("roto", 0)
	assert_false(_inventario.puede_agregar(invalido, 1))
	assert_eq(_inventario.agregar(invalido, 5), 5)
	assert_eq(_inventario.cantidad_de(invalido), 0)
	assert_null(_inventario.espacio(0))
