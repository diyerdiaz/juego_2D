extends GutTest

const ESCENA: PackedScene = preload("res://scenes/navidad/arbol_navidad.tscn")


func before_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func _arbol() -> StaticBody2D:
	var arbol := ESCENA.instantiate() as StaticBody2D
	add_child_autofree(arbol)
	return arbol


func test_es_un_arbol_grande_de_48_por_80_con_la_base_en_el_origen() -> void:
	var sprite := _arbol().get_node("Copa/Sprite2D") as Sprite2D
	assert_eq(sprite.texture.get_size(), Vector2(48, 80))
	assert_eq(sprite.position.y, -40.0)


func test_solo_el_tronco_colisiona() -> void:
	var arbol: StaticBody2D = _arbol()
	assert_true(arbol.get_collision_layer_value(1))
	var formas: Array[Node] = arbol.find_children("*", "CollisionShape2D", true, false)
	assert_eq(formas.size(), 1)
	var forma := (formas[0] as CollisionShape2D).shape as RectangleShape2D
	assert_lte(forma.size.x, 12.0)
	assert_lte(forma.size.y, 10.0)


func test_las_luces_titilan_con_cuatro_cuadros() -> void:
	var luces := _arbol().get_node("Copa/Luces") as AnimatedSprite2D
	assert_eq(luces.sprite_frames.get_frame_count("luces"), 4)
	var inicial: int = luces.frame
	await wait_until(func() -> bool: return luces.frame != inicial, 2.0)
	assert_ne(luces.frame, inicial)


func test_tiene_un_halo_de_luz_suave_y_apagable() -> void:
	var luz := _arbol().get_node("Copa/Halo") as PointLight2D
	assert_not_null(luz.texture)
	assert_gt(luz.energy, 0.0)
	assert_lt(luz.energy, 1.0)


func test_se_mece_con_el_viento_inclinando_la_copa() -> void:
	var arbol: StaticBody2D = _arbol()
	var mecer := arbol.get_node("MecerConViento") as MecerConViento
	var copa := arbol.get_node("Copa") as Node2D
	assert_eq(mecer.objetivo, copa)
	mecer.recibir_viento(Vector2(90, 0))
	for i: int in 60:
		mecer.actualizar(0.1)
	assert_gt(copa.skew, 0.01)


func test_con_navidad_desactivada_se_oculta_y_no_colisiona() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var arbol: StaticBody2D = _arbol()
	assert_false(arbol.visible)
	assert_eq(arbol.collision_layer, 0)
