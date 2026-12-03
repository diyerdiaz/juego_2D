extends BaseTestAlborada
## Casos límite del robo: evento terminando, doble cruce, configuración inválida y botines raros.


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


func test_el_globo_del_aviso_va_al_grunon_mas_reciente_que_no_escapa() -> void:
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
