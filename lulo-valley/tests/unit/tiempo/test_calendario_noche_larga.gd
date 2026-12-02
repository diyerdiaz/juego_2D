extends GutTest

const HORA_LIMITE: int = 26 * 60
const AMANECER: int = 30 * 60
const NOCHE_LARGA: int = AMANECER + 90

var _calendario: Calendario


func before_each() -> void:
	_calendario = Calendario.new()


func test_por_defecto_el_limite_es_las_2_de_la_madrugada() -> void:
	assert_eq(_calendario.hora_limite(), HORA_LIMITE)


func test_sin_postergar_adelantar_sigue_topado_antes_del_limite() -> void:
	_calendario.adelantar_a(AMANECER)
	assert_eq(_calendario.minutos_del_dia, HORA_LIMITE - 1)


func test_postergar_mueve_el_limite_y_deja_adelantar_hasta_el_amanecer() -> void:
	_calendario.postergar_hora_limite(NOCHE_LARGA)
	_calendario.adelantar_a(AMANECER)
	assert_eq(_calendario.hora_limite(), NOCHE_LARGA)
	assert_eq(_calendario.minutos_del_dia, AMANECER)
	assert_eq(_calendario.texto_hora(), "06:00")


func test_con_el_limite_postergado_no_manda_a_dormir_a_las_2() -> void:
	_calendario.postergar_hora_limite(NOCHE_LARGA)
	_calendario.adelantar_a(HORA_LIMITE - 1)
	watch_signals(_calendario)
	_calendario.avanzar(5.0)
	assert_signal_not_emitted(_calendario, "hora_limite_alcanzada")
	assert_eq(_calendario.dia, 1)


func test_al_llegar_al_limite_postergado_si_manda_a_dormir() -> void:
	_calendario.postergar_hora_limite(NOCHE_LARGA)
	_calendario.adelantar_a(NOCHE_LARGA - 1)
	watch_signals(_calendario)
	_calendario.avanzar(2.0)
	assert_signal_emit_count(_calendario, "hora_limite_alcanzada", 1)


func test_postergar_no_acepta_un_limite_menor_que_el_normal() -> void:
	_calendario.postergar_hora_limite(HORA_LIMITE - 60)
	assert_eq(_calendario.hora_limite(), HORA_LIMITE)


func test_al_restaurar_pasada_la_hora_normal_manda_a_dormir_enseguida() -> void:
	_calendario.postergar_hora_limite(NOCHE_LARGA)
	_calendario.adelantar_a(AMANECER)
	_calendario.restaurar_hora_limite()
	assert_eq(_calendario.hora_limite(), HORA_LIMITE)
	watch_signals(_calendario)
	_calendario.avanzar(1.0)
	assert_signal_emit_count(_calendario, "hora_limite_alcanzada", 1)


func test_dormir_restaura_el_limite_normal() -> void:
	_calendario.postergar_hora_limite(NOCHE_LARGA)
	_calendario.dormir()
	assert_eq(_calendario.hora_limite(), HORA_LIMITE)
