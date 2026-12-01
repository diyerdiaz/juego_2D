extends GutTest

const ESCENA_CASA: PackedScene = preload("res://scenes/objetos/casa.tscn")
const ESCENA_INTERIOR: PackedScene = preload("res://scenes/mundo/interior_casa.tscn")


func test_el_exterior_es_un_cuerpo_solido_de_96x96_en_la_capa_1() -> void:
	var casa := ESCENA_CASA.instantiate() as StaticBody2D
	add_child_autofree(casa)
	assert_true(casa.get_collision_layer_value(1))
	var forma := (casa.get_node("CollisionShape2D") as CollisionShape2D).shape as RectangleShape2D
	assert_eq(forma.size, Vector2(96, 96))
	var sprite := casa.get_node("Sprite2D") as Sprite2D
	assert_eq(sprite.texture.get_size(), Vector2(96, 96))


func test_la_puerta_es_un_interactuable_de_la_capa_3() -> void:
	var casa := ESCENA_CASA.instantiate() as StaticBody2D
	add_child_autofree(casa)
	var puerta := casa.get_node("Puerta") as Puerta
	assert_true(puerta.get_collision_layer_value(3))
	assert_true(puerta.is_in_group("interactuables"))
	assert_not_null(puerta.get_node("CollisionShape2D") as CollisionShape2D)
	assert_not_null(casa.get_node("MarcadorSalida") as Marker2D)


func test_interactuar_con_la_puerta_pide_un_traslado_al_destino() -> void:
	var puerta := Puerta.new()
	var destino := Marker2D.new()
	destino.position = Vector2(300, 40)
	add_child_autofree(destino)
	add_child_autofree(puerta)
	puerta.destino = destino
	watch_signals(BusEventos)
	assert_true(puerta.interactuar())
	assert_signal_emitted_with_parameters(BusEventos, "traslado_solicitado", [Vector2(300, 40)])


func test_una_puerta_sin_destino_no_hace_nada() -> void:
	var puerta := Puerta.new()
	add_child_autofree(puerta)
	watch_signals(BusEventos)
	assert_false(puerta.interactuar())
	assert_signal_not_emitted(BusEventos, "traslado_solicitado")


func test_el_interior_tiene_piso_paredes_cama_y_salida() -> void:
	var interior := ESCENA_INTERIOR.instantiate() as Node2D
	add_child_autofree(interior)
	assert_not_null(interior.get_node("Piso") as Sprite2D)
	assert_not_null(interior.get_node("Cama") as Cama)
	assert_not_null(interior.get_node("PuertaSalida") as Puerta)
	assert_not_null(interior.get_node("MarcadorEntrada") as Marker2D)
	var paredes := interior.get_node("Paredes") as StaticBody2D
	assert_true(paredes.get_collision_layer_value(1))
	assert_gte(paredes.get_child_count(), 4)
	for hijo in paredes.get_children():
		if hijo is CollisionShape2D:
			assert_not_null((hijo as CollisionShape2D).shape)


func test_el_interior_se_dibuja_debajo_del_jugador() -> void:
	var interior := ESCENA_INTERIOR.instantiate() as Node2D
	add_child_autofree(interior)
	assert_lt(interior.z_index, 0)
