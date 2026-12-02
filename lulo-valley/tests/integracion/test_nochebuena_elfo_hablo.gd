extends BaseTestNochebuena

var _frases: Array[String] = []
var _coincide_con_el_globo: Array[bool] = []
var _hablan_los_siguientes: Array[bool] = []


func _al_hablar(frase: String) -> void:
	var turno: int = _frases.size()
	_frases.append(frase)
	var globo: GloboDialogo = evento.elfos[turno].globo_actual()
	_coincide_con_el_globo.append(globo != null and globo.texto() == frase)
	for siguiente in range(turno + 1, evento.elfos.size()):
		_hablan_los_siguientes.append(evento.elfos[siguiente].globo_actual() != null)


func test_avisa_cada_frase_por_turnos_y_coincide_con_el_globo_en_ese_momento() -> void:
	await llegar_a_la_persecucion()
	recuperar(TEXTOS.cantidad_regalos)
	evento.elfo_hablo.connect(_al_hablar)
	llegar_el_amanecer()
	await wait_until(func() -> bool: return _frases.size() == TEXTOS.cantidad_regalos, ESPERA)
	assert_eq(_frases.size(), TEXTOS.cantidad_regalos)
	for turno in _frases.size():
		var regalo: int = evento.persecucion.regalo_para_elfo(turno)
		assert_eq(_frases[turno], TEXTOS.frase_del_elfo(turno, regalo), "turno %s" % turno)
	assert_does_not_have(_coincide_con_el_globo, false)
	assert_does_not_have(_hablan_los_siguientes, true)
