extends GutTest

var _calendario: Calendario


func before_each() -> void:
	_calendario = Calendario.new()


func test_adelantar_pone_el_reloj_en_la_hora_pedida() -> void:
	_calendario.adelantar_a(20 * 60)
	assert_eq(_calendario.minutos_del_dia, 20 * 60)
	assert_eq(_calendario.texto_hora(), "20:00")


func test_el_siguiente_avance_parte_de_la_hora_adelantada() -> void:
	_calendario.adelantar_a(20 * 60)
	_calendario.avanzar(5.0)
	assert_eq(_calendario.minutos_del_dia, 20 * 60 + 5)


func test_adelantar_emite_minuto_cambiado() -> void:
	watch_signals(_calendario)
	_calendario.adelantar_a(20 * 60)
	assert_signal_emitted(_calendario, "minuto_cambiado")


func test_adelantar_a_la_misma_hora_no_emite() -> void:
	watch_signals(_calendario)
	_calendario.adelantar_a(Calendario.MINUTOS_INICIO_DIA)
	assert_signal_not_emitted(_calendario, "minuto_cambiado")


func test_adelantar_no_dispara_la_hora_limite() -> void:
	watch_signals(_calendario)
	_calendario.adelantar_a(24 * 60)
	assert_signal_not_emitted(_calendario, "hora_limite_alcanzada")
	assert_eq(_calendario.dia, 1)


func test_retroceder_dentro_del_mismo_dia_rearma_la_hora_limite() -> void:
	_calendario.avanzar(Calendario.MINUTOS_HORA_LIMITE)
	_calendario.adelantar_a(20 * 60)
	watch_signals(_calendario)
	_calendario.adelantar_a(Calendario.MINUTOS_HORA_LIMITE - 1)
	_calendario.avanzar(1.0)
	assert_signal_emitted(_calendario, "hora_limite_alcanzada")


func test_adelantar_mas_alla_de_la_hora_limite_se_recorta_para_no_forzar_el_sueno() -> void:
	_calendario.adelantar_a(Calendario.MINUTOS_HORA_LIMITE + 100)
	assert_eq(_calendario.minutos_del_dia, Calendario.MINUTOS_HORA_LIMITE - 1)
