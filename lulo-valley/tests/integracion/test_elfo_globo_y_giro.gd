extends GutTest
## Extras del elfo para los personajes que caminan: cerrar su globo y mirar a un lado.

const ESCENA: PackedScene = preload("res://scenes/entidades/elfo.tscn")

var _elfo: Elfo


func before_each() -> void:
	_elfo = ESCENA.instantiate() as Elfo
	add_child_autofree(_elfo)


func test_cerrar_globo_quita_el_globo_actual() -> void:
	_elfo.decir("Hola", 3.0)
	assert_not_null(_elfo.globo_actual())
	_elfo.cerrar_globo()
	assert_null(_elfo.globo_actual())


func test_cerrar_globo_sin_globo_no_falla() -> void:
	_elfo.cerrar_globo()
	assert_null(_elfo.globo_actual())


func test_voltear_gira_solo_el_dibujo_y_no_el_globo() -> void:
	var sprite := _elfo.get_node("AnimatedSprite2D") as AnimatedSprite2D
	_elfo.voltear(true)
	assert_true(sprite.flip_h)
	_elfo.voltear(false)
	assert_false(sprite.flip_h)
	assert_eq(_elfo.scale, Vector2.ONE)
