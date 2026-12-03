extends BaseTestNovenaJM
## La caminata de José y María hacia la novena: salen, avanzan, se asustan con los Gruñones y
## siguen cuando el jugador los atrapa. Nunca hay derrota ni límite de tiempo.


func test_al_iniciar_aparecen_jose_y_maria_en_el_inicio_de_la_ruta_caminando() -> void:
	crear_evento()
	assert_eq(evento.jose.variante, 0)
	assert_eq(evento.maria.variante, 1)
	assert_eq(evento.jose.position, evento.ruta[0])
	assert_eq(evento.jose.animacion(), &"caminar")
	assert_eq(evento.maria.animacion(), &"caminar")


func test_al_iniciar_jose_avisa_y_los_elfos_de_la_novena_quedan_callados() -> void:
	crear_evento()
	assert_eq(evento.jose.globo_actual().texto(), evento.datos.mensaje_inicio)
	assert_true(novena.en_espera())
	assert_true(evento.marcador_visible())


func test_avanzar_mueve_a_jose_por_la_ruta_y_maria_va_detras() -> void:
	crear_evento()
	evento.avanzar(2.0)
	var esperado: float = 2.0 * evento.velocidad_caminata
	assert_eq(evento.jose.position, evento.ruta_caminata.posicion_en(esperado))
	assert_eq(evento.maria.position, evento.ruta_caminata.posicion_en(esperado - evento.rezago))
	assert_gt(evento.jose.position.x, evento.ruta[0].x)


func test_sin_grunones_llegan_a_la_novena_y_se_ponen_a_cantar() -> void:
	crear_evento()
	evento.avanzar(10000.0)
	assert_true(evento.escolta.llegaron())
	await esperar_a(func() -> bool: return evento.jose.animacion() == &"cantar")
	assert_eq(evento.jose.animacion(), &"cantar")
	assert_eq(evento.maria.animacion(), &"cantar")


func test_en_los_hitos_salen_grunones_acechando_a_los_peregrinos() -> void:
	crear_evento(true, true)
	assert_eq(grunones_vivos().size(), 0)
	avanzar_hasta(0.15)
	var salidos: int = evento.grunones.size()
	assert_gt(salidos, 0)
	for grunon: Grunon in evento.grunones:
		assert_eq(grunon.estado(), Grunon.Estado.ACECHANDO)


func test_un_grunon_que_los_alcanza_los_detiene_y_uno_solo_grita() -> void:
	crear_evento(true, true)
	avanzar_hasta(0.15)
	apurar_grunones()
	await esperar_a(func() -> bool: return evento.escolta.fase() == EscoltaNovena.Fase.ASUSTADOS)
	assert_eq(evento.escolta.fase(), EscoltaNovena.Fase.ASUSTADOS)
	var antes: Vector2 = evento.jose.position
	evento.avanzar(5.0)
	assert_eq(evento.jose.position, antes, "no avanzan con un Gruñón encima")
	assert_eq(evento.jose.animacion(), &"asustado")
	assert_eq(evento.maria.animacion(), &"asustado")
	await wait_seconds(0.1)
	assert_eq(globos_visibles(), 1)


func test_nunca_hay_derrota_ni_limite_de_tiempo_mientras_estan_asustados() -> void:
	crear_evento(true, true)
	avanzar_hasta(0.15)
	apurar_grunones()
	await esperar_a(func() -> bool: return evento.escolta.amenazas() > 0)
	await wait_seconds(1.0)
	assert_false(evento.esta_terminando())
	assert_false(evento.esta_completado())


func test_atrapar_al_grunon_los_alivia_y_siguen_caminando() -> void:
	crear_evento(true, true)
	avanzar_hasta(0.15)
	apurar_grunones()
	await esperar_a(func() -> bool: return evento.escolta.amenazas() > 0)
	for grunon: Grunon in grunones_vivos():
		grunon.atrapar()
	await esperar_a(func() -> bool: return evento.escolta.amenazas() == 0)
	assert_eq(evento.escolta.fase(), EscoltaNovena.Fase.CAMINANDO)
	var antes: Vector2 = evento.jose.position
	evento.avanzar(1.0)
	assert_ne(evento.jose.position, antes)
	assert_eq(evento.jose.animacion(), &"caminar")
	assert_gt(evento.atrapados(), 0)


func test_atrapar_a_un_grunon_antes_de_que_los_alcance_no_los_detiene() -> void:
	crear_evento(true, true)
	avanzar_hasta(0.15)
	for grunon: Grunon in grunones_vivos():
		grunon.atrapar()
	assert_eq(evento.escolta.amenazas(), 0)
	assert_eq(evento.escolta.fase(), EscoltaNovena.Fase.CAMINANDO)


func test_el_contador_cuenta_los_grunones_atrapados() -> void:
	crear_evento(true, true)
	var total: int = evento.hitos_acecho.size()
	assert_eq(total, 2)
	assert_eq(evento.texto_contador(), "Gruñones atrapados: 0 / %d" % total)
	avanzar_hasta(0.15)
	for grunon: Grunon in grunones_vivos():
		grunon.atrapar()
	assert_eq(evento.atrapados(), total)
	assert_eq(evento.texto_contador(), "Gruñones atrapados: %d / %d" % [total, total])


func test_los_grunones_sacan_el_frente_por_el_lado_de_la_ruta() -> void:
	crear_evento(true, true)
	avanzar_hasta(0.15)
	for grunon: Grunon in evento.grunones:
		var separacion: float = grunon.position.distance_to(evento.jose.position)
		assert_gt(separacion, Grunon.DISTANCIA_ACOSO, "no aparecen encima de la víctima")
