extends GutTest


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _crear_reloj() -> RelojMundo:
	var reloj := RelojMundo.new()
	add_child_autofree(reloj)
	return reloj


func test_el_reloj_avanza_el_calendario_con_delta() -> void:
	var reloj := _crear_reloj()
	reloj._process(30.0)
	assert_eq(EstadoJuego.calendario.minutos_del_dia, 360 + 30)


func test_el_multiplicador_acelera_el_reloj() -> void:
	var reloj := _crear_reloj()
	reloj.multiplicador = 10.0
	reloj._process(3.0)
	assert_eq(EstadoJuego.calendario.minutos_del_dia, 360 + 30)


func test_el_reloj_corre_con_los_frames() -> void:
	var reloj := _crear_reloj()
	reloj.multiplicador = 600.0
	await get_tree().create_timer(0.3).timeout
	assert_gt(EstadoJuego.calendario.minutos_del_dia, 360)


func test_el_reloj_respeta_la_pausa() -> void:
	var reloj := _crear_reloj()
	reloj.multiplicador = 600.0
	assert_ne(reloj.process_mode, Node.PROCESS_MODE_ALWAYS)
	get_tree().paused = true
	await get_tree().create_timer(0.3, true, false, true).timeout
	assert_eq(EstadoJuego.calendario.minutos_del_dia, 360)
