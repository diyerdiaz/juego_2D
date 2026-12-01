extends GutTest


func test_rechaza_items_con_pila_maxima_menor_que_1() -> void:
	var inventario := Inventario.new()
	var invalido := DatosItem.new()
	invalido.id = "roto"
	invalido.max_pila = 0
	assert_false(inventario.puede_agregar(invalido, 1))
	assert_eq(inventario.agregar(invalido, 5), 5)
	assert_eq(inventario.cantidad_de(invalido), 0)
	assert_null(inventario.espacio(0))
