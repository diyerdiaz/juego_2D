extends BaseTestAlborada
## Entrega: E junto a los elfos entrega todas las cervezas que lleve; cada elfo recibe una
## y brinda, y uno solo da las gracias para que el mensaje se lea. Con las cuatro entregadas
## hay pólvora y el evento termina.


func _elfos_con_globo() -> Array[String]:
	var textos: Array[String] = []
	for elfo: Elfo in alborada.elfos:
		if elfo.globo_actual() != null:
			textos.append(elfo.globo_actual().texto())
	return textos


func test_la_zona_de_entrega_esta_junto_a_los_elfos_y_es_interactuable() -> void:
	var zona := alborada.get_node("ZonaEntrega") as ZonaEntrega
	assert_true(zona.is_in_group(&"interactuables"))
	for elfo: Elfo in alborada.elfos:
		assert_lt(zona.global_position.distance_to(elfo.global_position), 60.0)


func test_entregar_sin_cervezas_hace_que_un_elfo_pida_las_cervezas() -> void:
	var zona := alborada.get_node("ZonaEntrega") as ZonaEntrega
	watch_signals(alborada)
	assert_true(zona.interactuar())
	assert_signal_emitted(alborada, "sin_cervezas_avisado")
	assert_has(_elfos_con_globo(), alborada.mensaje_sin_cervezas)
	assert_eq(alborada.reto.entregadas(), 0)


func test_el_aviso_sin_cervezas_tiene_enfriamiento() -> void:
	var zona := alborada.get_node("ZonaEntrega") as ZonaEntrega
	assert_true(zona.interactuar())
	assert_false(zona.interactuar())


func test_entregar_da_una_cerveza_a_cada_elfo_que_comenta_y_brinda() -> void:
	recoger(3)
	watch_signals(alborada)
	assert_eq(alborada.entregar(), 3)
	assert_signal_emitted_with_parameters(alborada, "cervezas_entregadas", [3])
	assert_eq(alborada.reto.entregadas(), 3)
	assert_eq(alborada.texto_contador(), "Cervezas: 3 / 4")
	for indice in 3:
		assert_eq(alborada.elfos[indice].animacion(), &"brindar")
	assert_eq(alborada.elfos[3].animacion(), &"quieto", "el cuarto sigue esperando")


func test_entregar_por_partes_funciona_con_una_o_varias() -> void:
	recoger(1)
	assert_eq(alborada.entregar(), 1)
	recoger(2)
	assert_eq(alborada.entregar(), 2)
	assert_eq(alborada.reto.entregadas(), 3)
	assert_false(alborada.esta_completado())


func test_e_en_la_zona_entrega_lo_que_lleva() -> void:
	recoger(2)
	var zona := alborada.get_node("ZonaEntrega") as ZonaEntrega
	assert_true(zona.interactuar())
	assert_eq(alborada.reto.entregadas(), 2)


func test_al_entregar_habla_un_solo_elfo_para_que_se_lea() -> void:
	recoger(4)
	alborada.entregar()
	var dichos: Array[String] = _elfos_con_globo()
	assert_eq(dichos.size(), 1, "un solo globo de agradecimiento")
	assert_has(alborada.celebracion.frases_entrega, dichos[0])


func test_cada_entrega_agradece_con_una_frase_distinta() -> void:
	recoger(1)
	alborada.entregar()
	var primera: Array[String] = _elfos_con_globo()
	recoger(1)
	alborada.entregar()
	var segunda: Array[String] = _elfos_con_globo()
	assert_eq(segunda.size(), 1)
	assert_ne(segunda[0], primera[0])


func test_al_entregar_las_cuatro_hay_polvora_y_mensaje_final() -> void:
	var fuegos := alborada.get_node("Fuegos") as FuegosArtificiales
	assert_false(fuegos.activo)
	recoger(4)
	watch_signals(alborada)
	alborada.entregar()
	assert_true(alborada.esta_completado())
	assert_signal_emitted(alborada, "reto_completado")
	assert_true(fuegos.activo)
	fuegos.avanzar(2.0)
	assert_gt(fuegos.cohetes_lanzados, 0)
	assert_eq(alborada.texto_mensaje(), alborada.mensaje_final)
	for elfo: Elfo in alborada.elfos:
		assert_eq(elfo.animacion(), &"brindar")


func test_tras_celebrar_el_evento_termina_solo() -> void:
	alborada.pausa_tras_celebrar = 0.2
	recoger(4)
	watch_signals(alborada)
	alborada.entregar()
	await wait_for_signal(alborada.evento_terminado, 4.0)
	assert_signal_emitted(alborada, "evento_terminado")
	assert_false((alborada.get_node("Fuegos") as FuegosArtificiales).activo)


func test_con_cervezas_pendientes_no_se_completa_ni_termina() -> void:
	alborada.pausa_tras_celebrar = 0.1
	recoger(3)
	alborada.entregar()
	await wait_seconds(1.0)
	assert_false(alborada.esta_completado())
	assert_false(alborada.esta_terminando())


func test_completado_la_zona_ya_no_es_interactuable() -> void:
	recoger(4)
	alborada.entregar()
	var zona := alborada.get_node("ZonaEntrega") as ZonaEntrega
	assert_false(zona.interactuar())
	assert_eq(alborada.entregar(), 0)


func test_el_reto_completo_con_robo_y_persecucion() -> void:
	await llegar_a_la_persecucion(4)
	atrapar_a_todos()
	assert_eq(alborada.entregar(), 4)
	assert_true(alborada.esta_completado())
