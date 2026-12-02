extends GutTest

const ESCENA: PackedScene = preload("res://scenes/objetos/pesebre.tscn")

var _pesebre: Pesebre


func before_each() -> void:
	_pesebre = ESCENA.instantiate() as Pesebre
	add_child_autofree(_pesebre)


func test_el_pesebre_mide_64_por_48() -> void:
	var sprite := _pesebre.get_node("Sprite2D") as Sprite2D
	assert_eq(sprite.texture.get_size(), Vector2(64, 48))


func test_tiene_colision_solo_en_la_base() -> void:
	assert_true(_pesebre.get_collision_layer_value(1))
	var forma := _pesebre.get_node("CollisionShape2D") as CollisionShape2D
	assert_not_null(forma.shape)
	assert_gt(forma.position.y, 0.0, "por debajo del centro del dibujo")
	assert_lte(forma.shape.get_rect().size.y, 12.0)


func test_tiene_una_estrella_encima() -> void:
	var estrella := _pesebre.get_node("Estrella") as Sprite2D
	var sprite := _pesebre.get_node("Sprite2D") as Sprite2D
	assert_not_null(estrella.texture)
	assert_lt(estrella.position.y, sprite.position.y - 20.0)


func test_la_estrella_titila() -> void:
	assert_true(_pesebre.esta_titilando())
	var estrella := _pesebre.get_node("Estrella") as Sprite2D
	var valores: Dictionary = {}
	for i in 12:
		valores[snappedf(estrella.modulate.a, 0.05)] = true
		await wait_seconds(0.1)
	assert_gt(valores.size(), 2, "el brillo cambia con el tiempo")


func test_la_luz_de_la_estrella_acompana_el_titilar() -> void:
	var luz := _pesebre.get_node("Luz") as PointLight2D
	assert_not_null(luz)
	assert_not_null(luz.texture)
	assert_gt(luz.energy, 0.0)


func test_se_puede_pausar_y_reanudar_el_titileo() -> void:
	_pesebre.pausar_titileo()
	assert_false(_pesebre.esta_titilando())
	_pesebre.reanudar_titileo()
	assert_true(_pesebre.esta_titilando())
