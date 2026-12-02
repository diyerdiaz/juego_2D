extends BaseTestNochebuena

const SEGUNDOS_MAXIMOS_RAPIDO: float = 3.0
const SEGUNDOS_MAXIMOS_PAUSA_DE_ELFOS: float = 2.0
const CAMBIOS_MINIMOS_VISIBLES: int = 5

var _minutos_vistos: Array[int] = []


func before_each() -> void:
	super.before_each()
	_minutos_vistos = []


func _anotar_minuto() -> void:
	_minutos_vistos.append(EstadoJuego.calendario.minutos_del_dia)


func _llegar_a_la_persecucion_y_vigilar_el_reloj() -> void:
	await llegar_a_la_persecucion()
	EstadoJuego.calendario.minuto_cambiado.connect(_anotar_minuto)


func after_each() -> void:
	if EstadoJuego.calendario.minuto_cambiado.is_connected(_anotar_minuto):
		EstadoJuego.calendario.minuto_cambiado.disconnect(_anotar_minuto)
	super.after_each()


func test_la_aceleracion_dura_entre_dos_y_tres_segundos() -> void:
	assert_gte(evento.duracion_amanecer_rapido, 2.0)
	assert_lte(evento.duracion_amanecer_rapido, SEGUNDOS_MAXIMOS_RAPIDO)


func test_los_elfos_llegan_enseguida_tras_el_amanecer_rapido() -> void:
	assert_lte(evento.pausa_elfos_tras_victoria, SEGUNDOS_MAXIMOS_PAUSA_DE_ELFOS)
	assert_lt(evento.pausa_elfos_tras_victoria, evento.pausa_antes_de_elfos)


func test_al_recuperar_el_cuarto_regalo_el_reloj_llega_al_amanecer() -> void:
	await _llegar_a_la_persecucion_y_vigilar_el_reloj()
	recuperar(TEXTOS.cantidad_regalos)
	await esperar_a(func() -> bool: return evento.esta_amanecido())
	assert_true(evento.esta_amanecido())
	assert_gte(EstadoJuego.calendario.minutos_del_dia, PersecucionRegalos.MINUTO_AMANECER)


func test_el_reloj_avanza_de_forma_visible_y_sin_retroceder() -> void:
	await _llegar_a_la_persecucion_y_vigilar_el_reloj()
	recuperar(TEXTOS.cantidad_regalos)
	await esperar_a(func() -> bool: return evento.esta_amanecido())
	assert_gte(_minutos_vistos.size(), CAMBIOS_MINIMOS_VISIBLES, "se ve correr el reloj")
	for indice in range(1, _minutos_vistos.size()):
		assert_gte(_minutos_vistos[indice], _minutos_vistos[indice - 1])


func test_tras_el_amanecer_rapido_llegan_los_cuatro_elfos() -> void:
	await _llegar_a_la_persecucion_y_vigilar_el_reloj()
	recuperar(TEXTOS.cantidad_regalos)
	await esperar_a(func() -> bool: return evento.elfos.size() == TEXTOS.cantidad_regalos)
	assert_eq(evento.elfos.size(), TEXTOS.cantidad_regalos)
	assert_eq(evento.persecucion.resultado(), PersecucionRegalos.Resultado.VICTORIA)


func test_el_amanecer_rapido_no_manda_a_dormir() -> void:
	var avisos: Array[int] = []
	BusEventos.dormir_solicitado.connect(func() -> void: avisos.append(1))
	await _llegar_a_la_persecucion_y_vigilar_el_reloj()
	recuperar(TEXTOS.cantidad_regalos)
	await esperar_a(func() -> bool: return evento.esta_amanecido())
	assert_eq(avisos.size(), 0)
	assert_eq(EstadoJuego.calendario.dia, 1)
	assert_eq(EstadoJuego.calendario.hora_limite(), NOCHE_LARGA)


func test_con_tres_regalos_el_reloj_no_se_acelera() -> void:
	await _llegar_a_la_persecucion_y_vigilar_el_reloj()
	var antes: int = EstadoJuego.calendario.minutos_del_dia
	recuperar(TEXTOS.cantidad_regalos - 1)
	await wait_seconds(SEGUNDOS_MAXIMOS_RAPIDO / ACELERACION * 2.0)
	assert_false(evento.esta_amanecido())
	assert_eq(EstadoJuego.calendario.minutos_del_dia, antes)
	assert_eq(_minutos_vistos.size(), 0)


func test_con_tres_regalos_se_espera_al_amanecer_normal() -> void:
	await _llegar_a_la_persecucion_y_vigilar_el_reloj()
	recuperar(TEXTOS.cantidad_regalos - 1)
	llegar_el_amanecer()
	assert_eq(evento.persecucion.resultado(), PersecucionRegalos.Resultado.DERROTA)
	await esperar_a(func() -> bool: return evento.elfos.size() == TEXTOS.cantidad_regalos)
	assert_eq(evento.elfos.size(), TEXTOS.cantidad_regalos)


func test_la_noche_completa_con_amanecer_rapido_termina_sola() -> void:
	await _llegar_a_la_persecucion_y_vigilar_el_reloj()
	recuperar(TEXTOS.cantidad_regalos)
	await esperar_a(func() -> bool: return evento.esta_terminando())
	assert_true(evento.esta_terminando())
