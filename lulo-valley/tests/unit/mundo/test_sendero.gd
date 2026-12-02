extends GutTest

var _sendero: Sendero


func before_each() -> void:
	_sendero = Sendero.new()
	add_child_autofree(_sendero)


func test_una_baldosa_aislada_expone_sus_cuatro_lados() -> void:
	_sendero.tramos = [Rect2i(0, 0, 1, 1)]
	assert_eq(_sendero.lados_expuestos(Vector2i(0, 0)).size(), 4)


func test_dos_baldosas_juntas_no_exponen_el_lado_que_comparten() -> void:
	_sendero.tramos = [Rect2i(0, 0, 2, 1)]
	var lados: Array[Vector2i] = _sendero.lados_expuestos(Vector2i(0, 0))
	assert_eq(lados.size(), 3)
	assert_false(lados.has(Vector2i.RIGHT))


func test_una_baldosa_interior_no_expone_ningun_lado() -> void:
	_sendero.tramos = [Rect2i(0, 0, 3, 3)]
	assert_eq(_sendero.lados_expuestos(Vector2i(1, 1)).size(), 0)


func test_el_borde_de_nieve_solo_se_dibuja_si_hay_textura_de_borde() -> void:
	_sendero.tramos = [Rect2i(0, 0, 2, 1)]
	assert_false(_sendero.dibuja_bordes())
	_sendero.textura_borde = load("res://assets/sprites/pasto.png") as Texture2D
	assert_true(_sendero.dibuja_bordes())


func test_los_tramos_que_se_cruzan_cuentan_como_uno_solo() -> void:
	_sendero.tramos = [Rect2i(0, 0, 3, 1), Rect2i(1, -2, 1, 3)]
	assert_false(_sendero.lados_expuestos(Vector2i(1, 0)).has(Vector2i.UP))
	assert_true(_sendero.lados_expuestos(Vector2i(0, 0)).has(Vector2i.UP))
