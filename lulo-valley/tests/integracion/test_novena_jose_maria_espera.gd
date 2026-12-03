extends BaseTestNovenaJM
## José y María esperan quietos, lejos de la novena, hasta que el jugador llega; entonces piden
## protección (un solo globo) y empiezan a caminar. Los ataques se reparten por el camino.


func test_empiezan_muy_lejos_de_la_novena() -> void:
	crear_evento(true, false, false)
	assert_gt(evento.ruta_caminata.longitud(), 1000.0, "la caminata es larga")
	assert_gt(evento.ruta[0].length(), DISTANCIA_MINIMA_A_LA_NOVENA, "salen lejos del pesebre")


func test_al_iniciar_esperan_quietos_sin_hablar_y_el_marcador_manda_a_buscarlos() -> void:
	crear_evento(true, false, false)
	assert_false(evento.en_marcha())
	assert_eq(evento.jose.animacion(), &"quieto")
	assert_eq(evento.maria.animacion(), &"quieto")
	assert_null(evento.jose.globo_actual())
	assert_eq(evento.texto_mensaje(), evento.mensaje_espera)
	assert_true(evento.marcador_visible())


func test_mientras_esperan_no_caminan_ni_salen_grunones() -> void:
	crear_evento(true, true, false)
	evento.avanzar(100.0)
	assert_eq(evento.jose.position, evento.ruta[0])
	assert_eq(evento.grunones.size(), 0)


func test_cuando_llega_el_jugador_piden_proteccion_y_echan_a_andar() -> void:
	crear_evento(true, false, false)
	var zona := evento.get_node("ZonaLlamado") as Area2D
	zona.body_entered.emit(Node2D.new())
	assert_true(evento.en_marcha())
	assert_eq(evento.jose.globo_actual().texto(), evento.datos.mensaje_inicio)
	assert_string_contains(evento.datos.mensaje_inicio, "protéjanos")
	assert_eq(evento.jose.animacion(), &"caminar")
	assert_eq(globos_visibles() <= 1, true)
	evento.avanzar(1.0)
	assert_ne(evento.jose.position, evento.ruta[0])


func test_empezar_la_marcha_dos_veces_no_repite_el_llamado() -> void:
	crear_evento(true, false, false)
	evento.empezar_marcha()
	var globo: GloboDialogo = evento.jose.globo_actual()
	evento.empezar_marcha()
	assert_eq(evento.jose.globo_actual(), globo)


func test_los_ataques_se_reparten_por_toda_la_ruta() -> void:
	var escena := ESCENA.instantiate() as NovenaJoseMaria
	var hitos: Array[float] = []
	for hito: float in escena.hitos_acecho:
		hitos.append(hito)
	escena.free()
	assert_gte(hitos.size(), 4)
	assert_gte(hitos[0], 0.1)
	assert_lte(hitos[hitos.size() - 1], 0.9)
	for indice in range(1, hitos.size()):
		assert_gte(hitos[indice] - hitos[indice - 1], 0.1, "ataques demasiado juntos")
