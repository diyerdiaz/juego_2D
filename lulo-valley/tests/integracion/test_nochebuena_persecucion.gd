extends BaseTestNochebuena


func test_atrapar_a_un_grunon_devuelve_su_regalo_y_sube_el_contador() -> void:
	await llegar_a_la_persecucion()
	var grunon: Grunon = grunones_que_huyen().front()
	var regalo: Regalo = grunon.regalo_llevado()
	watch_signals(evento)
	assert_true(grunon.interactuar())
	assert_eq(evento.persecucion.recuperados(), 1)
	assert_eq(evento.texto_contador(), "Regalos recuperados: 1/4")
	assert_signal_emit_count(evento, "regalo_recuperado", 1)
	await wait_for_signal(regalo.devuelto, 4.0)
	assert_eq(regalo.position, regalo.posicion_casa)
	assert_eq(regalo.get_parent(), evento)


func test_el_grunon_atrapado_se_va_sin_el_regalo_y_sale_de_la_lista() -> void:
	await llegar_a_la_persecucion()
	var grunon: Grunon = grunones_que_huyen().front()
	grunon.atrapar()
	assert_eq(grunon.estado(), Grunon.Estado.ESCAPANDO)
	await esperar_a(func() -> bool: return evento.grunones.size() == TEXTOS.cantidad_regalos - 1)
	assert_eq(evento.persecucion.pendientes(), TEXTOS.cantidad_regalos - 1)


func test_el_contador_sigue_a_cada_recuperacion() -> void:
	await llegar_a_la_persecucion()
	recuperar(3)
	assert_eq(evento.texto_contador(), "Regalos recuperados: 3/4")
	assert_ne(evento.texto_mensaje(), TEXTOS.mensaje_victoria)


func test_al_recuperar_los_cuatro_aparece_el_mensaje_de_victoria() -> void:
	await llegar_a_la_persecucion()
	recuperar(TEXTOS.cantidad_regalos)
	assert_eq(evento.persecucion.resultado(), PersecucionRegalos.Resultado.VICTORIA)
	assert_eq(evento.texto_contador(), "Regalos recuperados: 4/4")
	assert_eq(evento.texto_mensaje(), TEXTOS.mensaje_victoria)


func test_al_recuperar_todos_los_elfos_no_llegan_en_el_mismo_instante() -> void:
	await llegar_a_la_persecucion()
	recuperar(TEXTOS.cantidad_regalos)
	assert_true(evento.elfos.is_empty(), "primero corre el reloj hasta el amanecer")
	assert_false(evento.esta_amanecido())


func test_un_grunon_que_aun_no_tiene_el_regalo_no_se_puede_atrapar() -> void:
	evento.iniciar()
	await esperar_a(func() -> bool: return not evento.grunones.is_empty())
	var grunon: Grunon = evento.grunones.front()
	if not grunon.lleva_regalo():
		assert_false(grunon.interactuar())
	assert_eq(evento.persecucion.recuperados(), 0)
