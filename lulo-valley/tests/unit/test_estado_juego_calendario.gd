extends GutTest


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func test_la_partida_nueva_empieza_el_dia_1_a_las_6() -> void:
	assert_eq(EstadoJuego.calendario.dia, 1)
	assert_eq(EstadoJuego.calendario.texto_hora(), "06:00")


func test_nueva_partida_reinicia_el_calendario() -> void:
	var anterior: Calendario = EstadoJuego.calendario
	EstadoJuego.calendario.dormir()
	EstadoJuego.nueva_partida()
	assert_ne(EstadoJuego.calendario, anterior)
	assert_eq(EstadoJuego.calendario.dia, 1)


func test_dormir_emite_dia_cambiado_en_el_bus() -> void:
	watch_signals(BusEventos)
	EstadoJuego.calendario.dormir()
	assert_signal_emit_count(BusEventos, "dia_cambiado", 1)


func test_el_calendario_anterior_ya_no_emite_en_el_bus() -> void:
	var anterior: Calendario = EstadoJuego.calendario
	EstadoJuego.nueva_partida()
	watch_signals(BusEventos)
	anterior.dormir()
	assert_signal_not_emitted(BusEventos, "dia_cambiado")


func test_la_hora_limite_pide_dormir_por_el_bus() -> void:
	watch_signals(BusEventos)
	EstadoJuego.calendario.avanzar(26 * 60)
	assert_signal_emit_count(BusEventos, "dormir_solicitado", 1)
