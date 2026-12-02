extends BaseTestAlborada
## Mesa junto a la casa: las cuatro cervezas se recogen con E y el avance se ve en el marcador.


func test_el_reto_nace_con_cuatro_cervezas_en_la_mesa() -> void:
	assert_eq(alborada.reto.total(), 4)
	assert_eq(alborada.reto.en_mesa(), 4)
	assert_eq(alborada.get_node("MesaCasa/Botellas").get_child_count(), 4)


func test_la_mesa_esta_junto_a_la_casa_del_jugador() -> void:
	var casa: Vector2 = Vector2(-112, -64)
	var mesa := alborada.get_node("MesaCasa") as Node2D
	assert_between(mesa.global_position.distance_to(casa), 60.0, 140.0)


func test_la_mesa_es_una_zona_de_entrega_interactuable() -> void:
	var zona := alborada.get_node("MesaCasa/ZonaMesa") as ZonaEntrega
	assert_true(zona.is_in_group(&"interactuables"))
	assert_eq(zona.collision_layer, 4)


func test_e_en_la_mesa_recoge_una_cerveza_por_pulsacion() -> void:
	var zona := alborada.get_node("MesaCasa/ZonaMesa") as ZonaEntrega
	watch_signals(alborada)
	assert_true(zona.interactuar())
	assert_eq(alborada.reto.en_mano(), 1)
	assert_eq(alborada.reto.en_mesa(), 3)
	assert_signal_emitted_with_parameters(alborada, "cerveza_recogida", [0])
	await wait_physics_frames(1)
	assert_eq(alborada.get_node("MesaCasa/Botellas").get_child_count(), 3)


func test_al_recoger_las_cuatro_la_mesa_ya_no_responde_a_e() -> void:
	var zona := alborada.get_node("MesaCasa/ZonaMesa") as ZonaEntrega
	for _vuelta in 4:
		assert_true(zona.interactuar())
	assert_false(zona.interactuar())
	assert_false(zona.is_in_group(&"interactuables"))
	assert_eq(alborada.reto.en_mano(), 4)


func test_el_marcador_se_ve_sin_usar_el_hud_y_cuenta_las_cervezas() -> void:
	assert_true(alborada.marcador_visible())
	assert_eq(alborada.texto_contador(), "Cervezas: 0 / 4")
	recoger(2)
	assert_eq(alborada.texto_contador(), "Cervezas: 0 / 4  (llevas 2)")


func test_un_elfo_avisa_del_reto_al_empezar() -> void:
	var textos: Array[String] = []
	for elfo: Elfo in alborada.elfos:
		if elfo.globo_actual() != null:
			textos.append(elfo.globo_actual().texto())
	assert_has(textos, alborada.mensaje_inicio)
	assert_eq(alborada.texto_mensaje(), alborada.mensaje_inicio)


func test_al_recoger_el_mensaje_orienta_hacia_los_elfos() -> void:
	recoger(1)
	assert_eq(alborada.texto_mensaje(), alborada.mensaje_recogida)
