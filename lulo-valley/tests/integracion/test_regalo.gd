extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/regalo.tscn")
const CASA: Vector2 = Vector2(40, 52)

var _regalo: Regalo


func before_each() -> void:
	_regalo = ESCENA.instantiate() as Regalo
	_regalo.indice = 2
	_regalo.posicion_casa = CASA
	add_child_autofree(_regalo)


func test_cada_indice_tiene_su_color_en_la_hoja() -> void:
	var sprite := _regalo.get_node("Sprite2D") as Sprite2D
	assert_eq(sprite.hframes, Regalo.CANTIDAD_COLORES)
	assert_eq(sprite.frame, 2)
	_regalo.indice = 0
	assert_eq(sprite.frame, 0)


func test_el_indice_se_limita_a_los_colores_disponibles() -> void:
	_regalo.indice = 99
	assert_eq(_regalo.indice, Regalo.CANTIDAD_COLORES - 1)


func test_aparecer_lo_deja_a_tamano_normal_y_visible() -> void:
	_regalo.aparecer()
	await wait_seconds(Regalo.DURACION_APARICION + 0.2)
	assert_eq(_regalo.scale, Vector2.ONE)
	assert_eq(_regalo.modulate.a, 1.0)


func test_volver_a_la_casa_lo_lleva_a_su_sitio_y_avisa() -> void:
	_regalo.position = Vector2(300, 300)
	watch_signals(_regalo)
	_regalo.volver_a_la_casa()
	await wait_for_signal(_regalo.devuelto, 3.0)
	assert_signal_emitted(_regalo, "devuelto")
	assert_eq(_regalo.position, CASA)
