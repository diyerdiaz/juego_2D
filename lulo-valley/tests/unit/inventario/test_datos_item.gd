extends GutTest


func test_el_lulo_es_un_item_con_icono_y_pila_de_99() -> void:
	var item := load("res://datos/items/lulo.tres") as DatosItem
	assert_not_null(item)
	assert_eq(item.id, "lulo")
	assert_eq(item.max_pila, 99)
	assert_not_null(item.icono)


func test_la_semilla_de_lulo_es_un_item_con_icono() -> void:
	var item := load("res://datos/items/semilla_lulo.tres") as DatosItem
	assert_not_null(item)
	assert_eq(item.id, "semilla_lulo")
	assert_not_null(item.icono)


func test_el_valor_por_defecto_de_la_pila_es_99() -> void:
	assert_eq(DatosItem.new().max_pila, 99)
