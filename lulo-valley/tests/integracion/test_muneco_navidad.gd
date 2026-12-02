extends GutTest

const ESCENA: PackedScene = preload("res://scenes/navidad/muneco_navidad.tscn")


func before_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func _muneco(variante: MunecoNavidad.Variante) -> MunecoNavidad:
	var muneco := ESCENA.instantiate() as MunecoNavidad
	muneco.variante = variante
	add_child_autofree(muneco)
	return muneco


func test_el_muneco_de_nieve_usa_su_animacion_de_tres_cuadros() -> void:
	var sprite := _muneco(MunecoNavidad.Variante.NIEVE).get_node("AnimatedSprite2D") as AnimatedSprite2D
	assert_eq(sprite.animation, &"nieve")
	assert_eq(sprite.sprite_frames.get_frame_count(&"nieve"), 3)
	assert_true(sprite.is_playing())


func test_papa_noel_usa_su_propia_animacion() -> void:
	var sprite := _muneco(MunecoNavidad.Variante.PAPA_NOEL).get_node("AnimatedSprite2D") as AnimatedSprite2D
	assert_eq(sprite.animation, &"papa_noel")
	assert_eq(sprite.sprite_frames.get_frame_count(&"papa_noel"), 3)


func test_las_dos_variantes_se_ven_distintas() -> void:
	var nieve := _muneco(MunecoNavidad.Variante.NIEVE).get_node("AnimatedSprite2D") as AnimatedSprite2D
	var noel := _muneco(MunecoNavidad.Variante.PAPA_NOEL).get_node("AnimatedSprite2D") as AnimatedSprite2D
	var imagen_nieve: Image = nieve.sprite_frames.get_frame_texture(&"nieve", 0).get_image()
	var imagen_noel: Image = noel.sprite_frames.get_frame_texture(&"papa_noel", 0).get_image()
	assert_ne(imagen_nieve.get_data(), imagen_noel.get_data())


func test_cambiar_la_variante_en_marcha_cambia_la_animacion() -> void:
	var muneco: MunecoNavidad = _muneco(MunecoNavidad.Variante.NIEVE)
	muneco.variante = MunecoNavidad.Variante.PAPA_NOEL
	var sprite := muneco.get_node("AnimatedSprite2D") as AnimatedSprite2D
	assert_eq(sprite.animation, &"papa_noel")


func test_la_idle_cambia_de_cuadro() -> void:
	var sprite := _muneco(MunecoNavidad.Variante.NIEVE).get_node("AnimatedSprite2D") as AnimatedSprite2D
	var visto: Dictionary = {}
	for i: int in 60:
		visto[sprite.frame] = true
		await wait_frames(6)
		if visto.size() >= 2:
			break
	assert_gte(visto.size(), 2)


func test_colision_pequena_en_la_base() -> void:
	var muneco: MunecoNavidad = _muneco(MunecoNavidad.Variante.NIEVE)
	assert_true(muneco.get_collision_layer_value(1))
	var forma := (muneco.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	assert_lte(forma.size.x, 14.0)
	assert_lte(forma.size.y, 10.0)


func test_con_navidad_desactivada_se_oculta_y_no_colisiona() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var muneco: MunecoNavidad = _muneco(MunecoNavidad.Variante.NIEVE)
	assert_false(muneco.visible)
	assert_eq(muneco.collision_layer, 0)
