extends GutTest

const HORA_LIMITE: int = 26 * 60

var _calendario: Calendario


func before_each() -> void:
	_calendario = Calendario.new()


func test_empieza_el_dia_1_a_las_6_en_lluvias() -> void:
	assert_eq(_calendario.dia, 1)
	assert_eq(_calendario.minutos_del_dia, 360)
	assert_eq(_calendario.temporada(), Calendario.Temporada.LLUVIAS)
	assert_eq(_calendario.texto_hora(), "06:00")


func test_avanzar_convierte_segundos_reales_en_minutos_de_juego() -> void:
	_calendario.avanzar(90.0)
	assert_eq(_calendario.minutos_del_dia, 360 + 90)
	assert_eq(_calendario.texto_hora(), "07:30")


func test_un_dia_de_6_a_2_dura_unos_20_minutos_reales() -> void:
	var segundos: float = (HORA_LIMITE - 360) / Calendario.MINUTOS_JUEGO_POR_SEGUNDO_REAL
	assert_almost_eq(segundos, 20.0 * 60.0, 60.0)


func test_acumula_minutos_fraccionarios_sin_perder_precision() -> void:
	for i in 100:
		_calendario.avanzar(0.1)
	assert_eq(_calendario.minutos_del_dia, 360 + 10)


func test_es_independiente_de_los_fps() -> void:
	var a := Calendario.new()
	var b := Calendario.new()
	for i in 60 * 30:
		a.avanzar(1.0 / 30.0)
	for i in 60 * 144:
		b.avanzar(1.0 / 144.0)
	assert_eq(a.minutos_del_dia, b.minutos_del_dia)
	assert_eq(a.dia, b.dia)


func test_minuto_cambiado_solo_se_emite_al_cambiar_el_minuto_entero() -> void:
	watch_signals(_calendario)
	_calendario.avanzar(0.4)
	assert_signal_not_emitted(_calendario, "minuto_cambiado")
	_calendario.avanzar(0.4)
	assert_signal_emit_count(_calendario, "minuto_cambiado", 1)
	_calendario.avanzar(0.1)
	assert_signal_emit_count(_calendario, "minuto_cambiado", 1)


func test_texto_hora_pasada_la_medianoche() -> void:
	_calendario.avanzar(24 * 60 + 30 - 360)
	assert_eq(_calendario.texto_hora(), "00:30")
	_calendario.avanzar(89.0)
	assert_eq(_calendario.texto_hora(), "01:59")


func test_texto_hora_de_la_tarde() -> void:
	_calendario.avanzar(7 * 60 + 45)
	assert_eq(_calendario.texto_hora(), "13:45")


func test_emite_hora_limite_una_sola_vez_por_dia() -> void:
	watch_signals(_calendario)
	_calendario.avanzar(HORA_LIMITE - 360 - 1)
	assert_signal_not_emitted(_calendario, "hora_limite_alcanzada")
	_calendario.avanzar(1.0)
	_calendario.avanzar(30.0)
	assert_signal_emit_count(_calendario, "hora_limite_alcanzada", 1)


func test_hora_limite_se_vuelve_a_emitir_al_dia_siguiente() -> void:
	watch_signals(_calendario)
	_calendario.avanzar(HORA_LIMITE)
	_calendario.dormir()
	_calendario.avanzar(HORA_LIMITE)
	assert_signal_emit_count(_calendario, "hora_limite_alcanzada", 2)


func test_dormir_pasa_al_dia_siguiente_a_las_6() -> void:
	_calendario.avanzar(500.0)
	_calendario.dormir()
	assert_eq(_calendario.dia, 2)
	assert_eq(_calendario.minutos_del_dia, 360)
	assert_eq(_calendario.texto_hora(), "06:00")


func test_dormir_emite_dia_terminado_con_el_dia_que_termina() -> void:
	watch_signals(_calendario)
	_calendario.dormir()
	assert_signal_emitted_with_parameters(_calendario, "dia_terminado", [1])
	assert_eq(_calendario.dia, 2, "el estado ya está actualizado al emitir")


func test_dormir_descarta_los_minutos_fraccionarios() -> void:
	_calendario.avanzar(0.9)
	_calendario.dormir()
	assert_eq(_calendario.minutos_del_dia, 360)
	_calendario.avanzar(0.2)
	assert_eq(_calendario.minutos_del_dia, 360)


func test_la_temporada_cambia_cada_14_dias() -> void:
	for i in 13:
		_calendario.dormir()
	assert_eq(_calendario.dia, 14)
	assert_eq(_calendario.temporada(), Calendario.Temporada.LLUVIAS)
	_calendario.dormir()
	assert_eq(_calendario.dia, 15)
	assert_eq(_calendario.temporada(), Calendario.Temporada.SECA)
	for i in 14:
		_calendario.dormir()
	assert_eq(_calendario.temporada(), Calendario.Temporada.LLUVIAS)


func test_nombre_de_temporada_en_espanol() -> void:
	assert_eq(_calendario.nombre_temporada(), "Lluvias")
	for i in 14:
		_calendario.dormir()
	assert_eq(_calendario.nombre_temporada(), "Seca")
