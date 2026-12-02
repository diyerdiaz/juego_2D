extends GutTest

const ESCENA: PackedScene = preload("res://scenes/navidad/casa_navidad.tscn")


func before_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func _casa() -> Node2D:
	var casa := ESCENA.instantiate() as Node2D
	add_child_autofree(casa)
	return casa


func _colisiones(nodo: Node) -> Array[Node]:
	return nodo.find_children("*", "CollisionObject2D", true, false)


func test_la_capa_mide_lo_mismo_que_la_casa_y_comparte_su_origen() -> void:
	var casa: Node2D = _casa()
	var decoracion := casa.get_node("Decoracion") as Sprite2D
	var luces := casa.get_node("Luces") as AnimatedSprite2D
	assert_eq(decoracion.texture.get_size(), Vector2(96, 96))
	assert_true(decoracion.centered)
	assert_eq(decoracion.position, Vector2.ZERO)
	assert_eq(luces.position, Vector2.ZERO)
	assert_eq(luces.sprite_frames.get_frame_texture("luces", 0).get_size(), Vector2(96, 96))


func test_no_tiene_colision() -> void:
	assert_eq(_colisiones(_casa()).size(), 0)


func test_la_guirnalda_tiene_cuatro_cuadros_y_se_reproduce_sola() -> void:
	var luces := _casa().get_node("Luces") as AnimatedSprite2D
	assert_eq(luces.sprite_frames.get_frame_count("luces"), 4)
	assert_true(luces.is_playing())


func test_las_luces_cambian_de_cuadro_con_el_tiempo() -> void:
	var luces := _casa().get_node("Luces") as AnimatedSprite2D
	var inicial: int = luces.frame
	await wait_until(func() -> bool: return luces.frame != inicial, 2.0)
	assert_ne(luces.frame, inicial)


func test_los_cuadros_de_luces_tienen_colores_distintos() -> void:
	var luces := _casa().get_node("Luces") as AnimatedSprite2D
	var primero: Image = luces.sprite_frames.get_frame_texture("luces", 0).get_image()
	var segundo: Image = luces.sprite_frames.get_frame_texture("luces", 1).get_image()
	assert_ne(primero.get_data(), segundo.get_data())


func test_con_navidad_desactivada_queda_oculta_y_sin_animar() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var casa: Node2D = _casa()
	assert_false(casa.visible)
	assert_eq(casa.process_mode, Node.PROCESS_MODE_DISABLED)
