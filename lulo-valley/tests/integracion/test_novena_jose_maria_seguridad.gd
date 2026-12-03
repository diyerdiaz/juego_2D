extends BaseTestNovenaJM
## Redes de seguridad: un Gruñón que amenaza demasiado se rinde, el contador no engaña con los
## ahuyentados y la novena no solapa globos al volver.


func _asustar_a_los_peregrinos() -> void:
	crear_evento(true, true)
	avanzar_hasta(0.15)
	apurar_grunones()
	await esperar_a(func() -> bool: return evento.escolta.amenazas() > 0)


func test_un_grunon_que_amenaza_demasiado_se_rinde_y_siguen_caminando() -> void:
	await _asustar_a_los_peregrinos()
	evento.avanzar(evento.tiempo_maximo_amenaza + 1.0)
	assert_eq(evento.escolta.amenazas(), 0)
	assert_gt(evento.ahuyentados(), 0)
	assert_eq(evento.atrapados(), 0)
	for grunon: Grunon in grunones_vivos():
		assert_eq(grunon.estado(), Grunon.Estado.ESCAPANDO)


func test_antes_del_tiempo_maximo_siguen_asustados() -> void:
	await _asustar_a_los_peregrinos()
	evento.avanzar(evento.tiempo_maximo_amenaza * 0.5)
	assert_gt(evento.escolta.amenazas(), 0)
	assert_eq(evento.ahuyentados(), 0)


func test_los_grunones_que_huyen_al_llegar_cuentan_como_ahuyentados() -> void:
	crear_evento(true, true)
	avanzar_hasta(0.15)
	var cercanos: int = grunones_vivos().size()
	evento.avanzar(10000.0)
	assert_eq(evento.ahuyentados(), cercanos)
	assert_string_contains(evento.texto_contador(), "ahuyentados %d" % cercanos)


func test_sin_ahuyentados_el_contador_no_los_menciona() -> void:
	crear_evento(true, true)
	assert_false(evento.texto_contador().contains("ahuyentados"))


func test_al_terminar_los_globos_de_los_elfos_se_cierran_antes_de_reanudar() -> void:
	crear_evento()
	evento.avanzar(10000.0)
	await esperar_a(func() -> bool: return evento.esta_completado())
	var globos_previos: Array[GloboDialogo] = []
	for elfo: Elfo in novena.elfos:
		if elfo.globo_actual() != null:
			globos_previos.append(elfo.globo_actual())
	evento.finalizar()
	for globo: GloboDialogo in globos_previos:
		assert_true(globo.is_queued_for_deletion() or not is_instance_valid(globo))
