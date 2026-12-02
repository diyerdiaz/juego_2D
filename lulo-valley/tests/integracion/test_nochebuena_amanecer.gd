extends BaseTestNochebuena

var _frases: Array[String] = []
var _por_elfo: Dictionary = {}


func before_each() -> void:
	super.before_each()
	_frases = []
	_por_elfo = {}


func _esperar_las_frases_de_los_elfos() -> void:
	await esperar_a(func() -> bool: return _recoger_frases())


## Los elfos hablan por turnos: se anota la frase de cada uno cuando aparece su globo.
func _recoger_frases() -> bool:
	for indice in evento.elfos.size():
		var globo: GloboDialogo = evento.elfos[indice].globo_actual()
		if globo != null:
			_por_elfo[indice] = globo.texto()
	_frases = []
	for indice in 4:
		_frases.append(_por_elfo.get(indice, "") as String)
	return not _frases.has("")


func test_el_amanecer_llega_a_las_6_de_la_manana_del_reloj() -> void:
	evento.iniciar()
	EstadoJuego.calendario.adelantar_a(AMANECER - 1)
	await wait_seconds(0.2)
	assert_false(evento.esta_amanecido())
	EstadoJuego.calendario.adelantar_a(AMANECER)
	await wait_seconds(0.2)
	assert_true(evento.esta_amanecido())


func test_amanecer_dos_veces_no_repite_nada() -> void:
	await llegar_a_la_persecucion()
	llegar_el_amanecer()
	llegar_el_amanecer()
	await esperar_a(func() -> bool: return evento.elfos.size() == 4)
	await wait_seconds(0.3)
	assert_eq(evento.elfos.size(), 4)


func test_si_faltan_regalos_los_grunones_escapan_y_aparece_el_mensaje_triste() -> void:
	await llegar_a_la_persecucion()
	recuperar(1)
	llegar_el_amanecer()
	assert_eq(evento.persecucion.resultado(), PersecucionRegalos.Resultado.DERROTA)
	assert_eq(evento.texto_mensaje(), TEXTOS.mensaje_derrota)
	await esperar_a(func() -> bool: return evento.grunones.is_empty())
	assert_true(evento.grunones.is_empty())


func test_si_se_recuperaron_los_cuatro_no_aparece_el_mensaje_triste() -> void:
	await llegar_a_la_persecucion()
	recuperar(TEXTOS.cantidad_regalos)
	llegar_el_amanecer()
	assert_eq(evento.persecucion.resultado(), PersecucionRegalos.Resultado.VICTORIA)
	assert_ne(evento.texto_mensaje(), TEXTOS.mensaje_derrota)


func test_al_amanecer_llegan_cuatro_elfos() -> void:
	await llegar_a_la_persecucion()
	recuperar(TEXTOS.cantidad_regalos)
	llegar_el_amanecer()
	await esperar_a(func() -> bool: return evento.elfos.size() == 4)
	assert_eq(evento.elfos.size(), 4)


func test_con_los_cuatro_regalos_cada_elfo_dice_un_comentario_distinto() -> void:
	await llegar_a_la_persecucion()
	recuperar(TEXTOS.cantidad_regalos)
	llegar_el_amanecer()
	await esperar_a(func() -> bool: return evento.elfos.size() == 4)
	await _esperar_las_frases_de_los_elfos()
	var frases: Array[String] = _frases
	var distintas: Dictionary = {}
	for frase in frases:
		distintas[frase] = true
		assert_has(TEXTOS.frases_regalo, frase)
	assert_eq(distintas.size(), 4)


func test_con_pocos_regalos_solo_esos_elfos_reciben_y_los_demas_son_amables() -> void:
	await llegar_a_la_persecucion()
	recuperar(2)
	llegar_el_amanecer()
	await esperar_a(func() -> bool: return evento.elfos.size() == 4)
	await _esperar_las_frases_de_los_elfos()
	var frases: Array[String] = _frases
	assert_has(TEXTOS.frases_regalo, frases[0])
	assert_has(TEXTOS.frases_regalo, frases[1])
	assert_eq(frases[2], TEXTOS.frases_sin_regalo[2])
	assert_eq(frases[3], TEXTOS.frases_sin_regalo[3])


func test_sin_ningun_regalo_todos_los_elfos_dicen_algo_amable() -> void:
	await llegar_a_la_persecucion()
	llegar_el_amanecer()
	await esperar_a(func() -> bool: return evento.elfos.size() == 4)
	await _esperar_las_frases_de_los_elfos()
	for indice in 4:
		assert_eq(_frases[indice], TEXTOS.frases_sin_regalo[indice])


func test_los_elfos_se_despiden_y_el_evento_termina_con_el_marcador_oculto() -> void:
	await llegar_a_la_persecucion()
	recuperar(TEXTOS.cantidad_regalos)
	llegar_el_amanecer()
	watch_signals(evento)
	await wait_for_signal(evento.evento_terminado, ESPERA)
	assert_signal_emitted(evento, "evento_terminado")
	assert_false(evento.marcador_visible())
	assert_true(evento.esta_terminando())
