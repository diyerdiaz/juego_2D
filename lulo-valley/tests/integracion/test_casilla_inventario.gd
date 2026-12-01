extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/casilla_inventario.tscn")
const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")

var _casilla: CasillaInventario


func before_each() -> void:
	_casilla = ESCENA.instantiate() as CasillaInventario
	add_child_autofree(_casilla)


func test_casilla_vacia_no_muestra_icono_ni_cantidad() -> void:
	_casilla.mostrar(null)
	assert_false((_casilla.get_node("%Icono") as TextureRect).visible)
	assert_false((_casilla.get_node("%Cantidad") as Label).visible)


func test_muestra_icono_y_cantidad_de_la_pila() -> void:
	_casilla.mostrar(PilaItem.new(LULO.item_cosecha, 7))
	var icono := _casilla.get_node("%Icono") as TextureRect
	assert_true(icono.visible)
	assert_eq(icono.texture, LULO.item_cosecha.icono)
	var cantidad := _casilla.get_node("%Cantidad") as Label
	assert_true(cantidad.visible)
	assert_eq(cantidad.text, "7")


func test_una_sola_unidad_no_muestra_numero() -> void:
	_casilla.mostrar(PilaItem.new(LULO.item_cosecha, 1))
	assert_false((_casilla.get_node("%Cantidad") as Label).visible)


func test_volver_a_vacio_oculta_todo() -> void:
	_casilla.mostrar(PilaItem.new(LULO.item_cosecha, 7))
	_casilla.mostrar(null)
	assert_false((_casilla.get_node("%Icono") as TextureRect).visible)
