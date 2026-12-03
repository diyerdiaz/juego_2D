extends BaseTestNovenaJM
## Al llegar a la novena, José, María y los elfos cantan un verso a la vez (nunca dos globos
## juntos) y luego el evento termina y la novena vuelve a su guion.


func _cantar_todo() -> Array[String]:
	var oidos: Array[String] = []
	var maximo: Array[int] = [0]
	var grabar: Callable = func() -> void:
		maximo[0] = maxi(maximo[0], globos_visibles())
		for globo: Node in escenario.find_children("*", "GloboDialogo", true, false):
			var texto: String = (globo as GloboDialogo).texto()
			if texto in evento.datos.versos and not texto in oidos:
				oidos.append(texto)
	evento.avanzar(10000.0)
	while not evento.esta_terminando() and not evento.esta_completado():
		grabar.call()
		await get_tree().process_frame
	for _cuadro in 3:
		grabar.call()
		await get_tree().process_frame
	oidos.append("maximo=%d" % maximo[0])
	return oidos


func test_cantan_todos_los_versos_en_orden_y_nunca_hay_dos_globos_a_la_vez() -> void:
	crear_evento()
	var resultado: Array[String] = await _cantar_todo()
	var maximo: String = resultado.pop_back()
	assert_eq(maximo, "maximo=1", "como mucho un globo visible a la vez")
	assert_eq(resultado.size(), evento.datos.versos.size(), "se oyeron todos los versos")
	for indice in resultado.size():
		assert_eq(resultado[indice], evento.datos.versos[indice])


func test_cantan_jose_maria_y_los_elfos_por_turnos() -> void:
	crear_evento()
	evento.avanzar(10000.0)
	var quienes: Array[Node] = []
	var vistos: Callable = func() -> void:
		for cantante: Elfo in evento.cantantes():
			var globo: GloboDialogo = cantante.globo_actual()
			if globo != null and globo.texto() in evento.datos.versos:
				if not cantante in quienes:
					quienes.append(cantante)
	await wait_until(
		func() -> bool:
			vistos.call()
			return evento.esta_completado(),
		ESPERA
	)
	assert_true(evento.jose in quienes)
	assert_true(evento.maria in quienes)
	assert_gt(quienes.size(), 2, "también cantan elfos de la novena")


func test_al_cantar_los_elfos_de_la_novena_tambien_cantan() -> void:
	crear_evento()
	evento.avanzar(10000.0)
	await esperar_a(func() -> bool: return evento.jose.animacion() == &"cantar")
	for elfo: Elfo in novena.elfos:
		assert_eq(elfo.animacion(), &"cantar")


func test_al_terminar_el_canto_el_evento_se_cierra_y_la_novena_vuelve() -> void:
	crear_evento()
	watch_signals(evento)
	evento.avanzar(10000.0)
	await esperar_a(func() -> bool: return evento.esta_terminando())
	assert_true(evento.esta_completado())
	assert_signal_emitted(evento, "canto_terminado")
	assert_false(novena.en_espera())
	assert_true(novena.corriendo())
	assert_false(evento.marcador_visible())
	await esperar_a(func() -> bool: return not is_instance_valid(evento))


func test_si_el_evento_se_retira_a_la_mitad_la_novena_no_queda_muda() -> void:
	crear_evento()
	assert_true(novena.en_espera())
	evento.free()
	assert_false(novena.en_espera())
	assert_true(novena.corriendo())


func test_sin_anfitrion_cantan_solo_jose_y_maria_sin_errores() -> void:
	crear_evento(false)
	assert_eq(evento.cantantes().size(), 2)
	evento.avanzar(10000.0)
	await esperar_a(func() -> bool: return evento.esta_terminando())
	assert_true(evento.esta_completado())


func test_con_un_grunon_cerca_al_llegar_los_demas_huyen_asustados_del_canto() -> void:
	crear_evento(true, true)
	avanzar_hasta(0.15)
	evento.avanzar(10000.0)
	for grunon: Grunon in grunones_vivos():
		assert_eq(grunon.estado(), Grunon.Estado.ESCAPANDO)
