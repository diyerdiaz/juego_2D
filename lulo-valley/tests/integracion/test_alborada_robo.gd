extends BaseTestAlborada
## El robo: al cruzar la línea del bosque con cervezas en la mano, Los Gruñones se las llevan.
## Cada cruce roba las que lleve en la mano; las ya recuperadas no se vuelven a robar.


func test_cruzar_sin_cervezas_no_provoca_robo() -> void:
	alborada.emboscar(punto_de_cruce())
	assert_eq(alborada.grunones.size(), 0)
	assert_eq(alborada.reto.robadas(), 0)


func test_el_robo_manda_un_grunon_por_cada_cerveza_que_se_lleva() -> void:
	recoger(3)
	watch_signals(alborada)
	alborada.emboscar(punto_de_cruce())
	assert_eq(alborada.grunones.size(), 3)
	assert_signal_emitted_with_parameters(alborada, "cervezas_robadas", [3])
	assert_eq(alborada.reto.en_mano(), 0)


func test_los_grunones_son_los_mismos_de_nochebuena() -> void:
	recoger(1)
	alborada.emboscar(punto_de_cruce())
	var grunon: Grunon = alborada.grunones.front()
	assert_eq(grunon.scene_file_path, "res://scenes/eventos/grunon.tscn")
	assert_eq(grunon.get_parent(), alborada)


func test_los_grunones_entran_por_el_bosque_dentro_de_su_zona_de_huida() -> void:
	recoger(4)
	alborada.emboscar(punto_de_cruce())
	for grunon: Grunon in alborada.grunones:
		assert_true(grunon.zona.has_point(grunon.position), "nace fuera del bosque")


func test_cada_grunon_se_lleva_su_cerveza_y_huye() -> void:
	await llegar_a_la_persecucion(4)
	assert_eq(grunones_que_huyen().size(), 4)
	for grunon: Grunon in alborada.grunones:
		assert_true(grunon.lleva_regalo())
		assert_true(grunon.botin_llevado() is Cerveza)
	assert_eq(alborada.reto.robadas(), 4)


func test_las_cervezas_caen_dentro_de_la_zona_del_bosque_aunque_se_cruce_lejos() -> void:
	recoger(2)
	alborada.emboscar(punto_de_cruce() + Vector2(0, 300))
	for cerveza: Cerveza in alborada.cervezas_en_juego():
		assert_true(alborada.zona_grunones.has_point(cerveza.position))


func test_el_marcador_cuenta_las_robadas() -> void:
	await llegar_a_la_persecucion(2)
	assert_eq(alborada.texto_contador(), "Cervezas: 0 / 4  (robadas 2)")
	assert_eq(alborada.texto_mensaje(), alborada.mensaje_robo)


func test_un_globo_sobre_un_grunon_avisa_lo_ocurrido() -> void:
	recoger(1)
	alborada.emboscar(punto_de_cruce())
	var globos: Array[String] = []
	for grunon: Grunon in alborada.grunones:
		for hijo: Node in grunon.get_children():
			if hijo is GloboDialogo:
				globos.append((hijo as GloboDialogo).texto())
	assert_has(globos, alborada.mensaje_robo)


func test_un_elfo_cuenta_lo_ocurrido() -> void:
	recoger(1)
	alborada.emboscar(punto_de_cruce())
	var dicho: String = ""
	for elfo: Elfo in alborada.elfos:
		if elfo.globo_actual() != null:
			dicho = elfo.globo_actual().texto()
	assert_eq(dicho, alborada.mensaje_robo)


func test_atrapar_a_un_grunon_recupera_su_cerveza() -> void:
	await llegar_a_la_persecucion(2)
	var grunon: Grunon = grunones_que_huyen().front()
	watch_signals(alborada)
	assert_true(grunon.interactuar())
	assert_eq(alborada.reto.robadas(), 1)
	assert_eq(alborada.reto.en_mano(), 1)
	assert_signal_emit_count(alborada, "cerveza_recuperada", 1)
	assert_eq(alborada.texto_contador(), "Cervezas: 0 / 4  (llevas 1, robadas 1)")


func test_atrapar_a_todos_deja_las_cervezas_otra_vez_en_la_mano() -> void:
	await llegar_a_la_persecucion(4)
	atrapar_a_todos()
	assert_eq(alborada.reto.en_mano(), 4)
	assert_eq(alborada.reto.robadas(), 0)
	assert_eq(alborada.texto_mensaje(), alborada.mensaje_recuperada)


func test_el_grunon_atrapado_se_va_y_sale_de_la_lista() -> void:
	await llegar_a_la_persecucion(1)
	var grunon: Grunon = alborada.grunones.front()
	grunon.velocidad_huida = VELOCIDAD_INSTANTANEA
	grunon.atrapar()
	await esperar_a(func() -> bool: return alborada.grunones.is_empty())
	assert_eq(alborada.grunones.size(), 0)


func test_la_cerveza_recuperada_no_se_vuelve_a_robar_en_otro_cruce() -> void:
	await llegar_a_la_persecucion(1)
	atrapar_a_todos()
	alborada.emboscar(punto_de_cruce())
	assert_eq(alborada.reto.en_mano(), 1)
	assert_eq(alborada.reto.robadas(), 0)


func test_cruzar_de_nuevo_con_cervezas_nuevas_las_roba() -> void:
	await llegar_a_la_persecucion(1)
	atrapar_a_todos()
	recoger(2)
	alborada.emboscar(punto_de_cruce())
	assert_eq(alborada.reto.en_mano(), 1, "solo queda la recuperada")
	assert_eq(alborada.reto.robadas(), 2)


func test_sin_prisa_los_grunones_no_se_van_solos() -> void:
	await llegar_a_la_persecucion(2)
	await wait_seconds(3.0)
	assert_eq(grunones_que_huyen().size(), 2)
	assert_eq(alborada.reto.robadas(), 2)


func test_los_grunones_huyen_por_el_bosque_hacia_el_este() -> void:
	await llegar_a_la_persecucion(1)
	var grunon: Grunon = alborada.grunones.front()
	assert_eq(grunon.ruta_de_escape, alborada.ruta_escape_grunones)
	assert_eq(grunon.zona, alborada.zona_grunones)
	assert_gt(alborada.ruta_escape_grunones.size(), 0)


func test_emboscar_con_el_evento_terminando_no_roba_nada() -> void:
	recoger(2)
	alborada.finalizar()
	alborada.emboscar(punto_de_cruce())
	assert_eq(alborada.reto.en_mano(), 2, "las cervezas siguen en la mano")
	assert_eq(alborada.reto.robadas(), 0)
	assert_eq(alborada.grunones.size(), 0)


func test_jugador_y_caballo_cruzando_a_la_vez_no_causan_doble_robo() -> void:
	recoger(2)
	watch_signals(alborada)
	alborada.emboscar(punto_de_cruce())
	alborada.emboscar(punto_de_cruce())
	assert_eq(alborada.grunones.size(), 2)
	assert_eq(alborada.reto.robadas(), 2)
	assert_signal_emit_count(alborada, "cervezas_robadas", 1)


func test_el_globo_del_aviso_va_al_gruñon_mas_reciente_que_no_escapa() -> void:
	await llegar_a_la_persecucion(1)
	var viejo: Grunon = alborada.grunones.front()
	viejo.atrapar()
	var globos_del_viejo: int = _cuenta_globos(viejo)
	recoger(1)
	alborada.emboscar(punto_de_cruce())
	var nuevo: Grunon = alborada.grunones.back()
	assert_ne(nuevo, viejo)
	assert_eq(_cuenta_globos(nuevo), 1, "habla el recién llegado")
	assert_eq(_cuenta_globos(viejo), globos_del_viejo, "el que escapa no vuelve a hablar")


func test_la_configuracion_sin_entradas_elfos_o_frases_no_es_valida() -> void:
	assert_true(alborada.configuracion_valida())
	alborada.puntos_entrada_grunones = PackedVector2Array()
	assert_false(alborada.configuracion_valida(), "sin puntos de entrada")


func test_la_configuracion_sin_frases_de_entrega_no_es_valida() -> void:
	alborada.celebracion = alborada.celebracion.duplicate()
	alborada.celebracion.frases_entrega = PackedStringArray()
	assert_false(alborada.configuracion_valida())


func test_la_configuracion_sin_elfos_no_es_valida() -> void:
	alborada.elfos = []
	assert_false(alborada.configuracion_valida())


func test_atrapar_con_un_botin_que_no_es_cerveza_no_rompe_nada() -> void:
	await llegar_a_la_persecucion(1)
	var grunon: Grunon = alborada.grunones.front()
	var intruso := Node2D.new()
	add_child_autofree(intruso)
	grunon.atrapado.emit(grunon, intruso)
	assert_eq(alborada.reto.robadas(), 1)


func test_si_no_se_puede_recuperar_la_cerveza_se_libera_el_nodo() -> void:
	await llegar_a_la_persecucion(1)
	var grunon: Grunon = alborada.grunones.front()
	var ajena := alborada.escena_cerveza.instantiate() as Cerveza
	ajena.indice = 3
	alborada.add_child(ajena)
	grunon.atrapado.emit(grunon, ajena)
	assert_true(ajena.is_queued_for_deletion())
	assert_eq(alborada.reto.robadas(), 1)


func test_al_agarrarla_el_grunon_la_cerveza_deja_de_saltar() -> void:
	recoger(1)
	alborada.emboscar(punto_de_cruce())
	var grunon: Grunon = alborada.grunones.front()
	grunon.velocidad_ir = VELOCIDAD_INSTANTANEA
	await esperar_a(func() -> bool: return grunon.lleva_regalo())
	await wait_seconds(alborada.DURACION_CAIDA + 0.2)
	assert_eq(grunon.botin_llevado().position, Grunon.LLEVA_EL_REGALO_EN)


func _cuenta_globos(grunon: Grunon) -> int:
	var cuenta: int = 0
	for hijo: Node in grunon.get_children():
		if hijo is GloboDialogo:
			cuenta += 1
	return cuenta
