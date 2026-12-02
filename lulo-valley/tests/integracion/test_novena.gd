extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/novena.tscn")
const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")
const FECHA_NOVENA: Dictionary = {"year": 2026, "month": 12, "day": 20}
const FECHA_VERANO: Dictionary = {"year": 2026, "month": 7, "day": 4}


func _crear(guion: GuionNovena = null, fecha: Dictionary = FECHA_NOVENA) -> Novena:
	var novena := ESCENA.instantiate() as Novena
	novena.fecha = fecha
	novena.ejecutar_al_iniciar = false
	if guion != null:
		novena.guion = guion
	add_child_autofree(novena)
	return novena


func _paso(
	elfo: int, accion: StringName, frase: String, etapa: StringName = &"gozos"
) -> PasoNovena:
	var paso := PasoNovena.new()
	paso.elfo = elfo
	paso.accion = accion
	paso.frase = frase
	paso.duracion = 2.0
	paso.etapa = etapa
	return paso


func _guion_corto() -> GuionNovena:
	var guion := GuionNovena.new()
	guion.bienvenida = "¡Bienvenido!"
	guion.duracion_bienvenida = 2.0
	var pasos: Array[PasoNovena] = [
		_paso(PasoNovena.TODOS, &"rezar", "Uno", &"oracion"),
		_paso(PasoNovena.TODOS, &"cantar", "Dos", &"gozos"),
		_paso(1, &"aplaudir", "Tres", &"villancicos"),
		_paso(PasoNovena.TODOS, &"quieto", "", &"pausa"),
	]
	guion.pasos = pasos
	return guion


func _zona(novena: Novena) -> Area2D:
	return novena.get_node("ZonaNovena") as Area2D


func test_hay_seis_elfos_con_variantes_distintas() -> void:
	var novena := _crear()
	assert_eq(novena.elfos.size(), 6)
	var variantes: Dictionary = {}
	for elfo: Elfo in novena.elfos:
		variantes[elfo.variante] = true
	assert_eq(variantes.size(), 6)


func test_los_elfos_forman_un_semicirculo_en_torno_al_pesebre() -> void:
	var novena := _crear()
	var pesebre := novena.get_node("Pesebre") as Pesebre
	var primero: Vector2 = novena.elfos[0].position
	var ultimo: Vector2 = novena.elfos[5].position
	assert_lt(primero.x, -30.0)
	assert_gt(ultimo.x, 30.0)
	assert_almost_eq(primero.x, -ultimo.x, 1.0, "simetrico")
	var centro: Vector2 = novena.elfos[2].position
	assert_gt(centro.y, primero.y, "el centro del arco queda mas cerca del jugador")
	for elfo: Elfo in novena.elfos:
		assert_gt(elfo.position.y, pesebre.position.y, "frente al pesebre")


func test_el_guion_real_se_carga_y_es_valido() -> void:
	var novena := _crear()
	assert_not_null(novena.guion)
	assert_true(novena.guion.es_valido(novena.elfos.size()))


func test_al_iniciar_aplica_el_primer_paso() -> void:
	var novena := _crear(_guion_corto())
	watch_signals(novena)
	novena.iniciar()
	assert_eq(novena.indice_actual(), 0)
	assert_signal_emitted_with_parameters(novena, "paso_iniciado", [0])
	for elfo: Elfo in novena.elfos:
		assert_eq(elfo.animacion(), &"rezar")


func test_recorre_los_pasos_en_orden() -> void:
	var novena := _crear(_guion_corto())
	watch_signals(novena)
	novena.iniciar()
	for esperado: int in [1, 2, 3]:
		novena.avanzar(2.0)
		assert_eq(novena.indice_actual(), esperado)
	assert_signal_emit_count(novena, "paso_iniciado", 4)


func test_no_cambia_de_paso_antes_de_cumplirse_la_duracion() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	novena.avanzar(1.9)
	assert_eq(novena.indice_actual(), 0)
	novena.avanzar(0.2)
	assert_eq(novena.indice_actual(), 1)


func test_al_terminar_vuelve_a_empezar() -> void:
	var novena := _crear(_guion_corto())
	watch_signals(novena)
	novena.iniciar()
	for i in 4:
		novena.avanzar(2.0)
	assert_eq(novena.indice_actual(), 0)
	assert_signal_emit_count(novena, "ciclo_completado", 1)
	assert_eq(novena.elfos[0].animacion(), &"rezar")


func test_cada_accion_pone_la_animacion_correcta_en_los_elfos() -> void:
	var novena := _crear()
	novena.iniciar()
	for i in novena.guion.pasos.size():
		var paso: PasoNovena = novena.guion.pasos[i]
		assert_eq(novena.indice_actual(), i)
		for indice in novena.elfos.size():
			if paso.elfo == PasoNovena.TODOS or paso.elfo == indice:
				assert_eq(novena.elfos[indice].animacion(), paso.accion, "paso %d" % i)
		novena.avanzar(paso.duracion)


func test_un_paso_individual_solo_mueve_a_ese_elfo() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	novena.avanzar(2.0)
	novena.avanzar(2.0)
	assert_eq(novena.elfos[1].animacion(), &"aplaudir")
	assert_eq(novena.elfos[0].animacion(), &"cantar")
	assert_eq(novena.elfos[1].globo_actual().texto(), "Tres")


func test_el_portavoz_es_un_elfo_del_extremo_para_no_tapar_el_pesebre() -> void:
	var novena := _crear()
	assert_eq(novena.portavoz(), novena.elfos[0])


func test_un_paso_para_todos_muestra_la_frase_en_el_globo_del_portavoz() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	var globo: GloboDialogo = novena.portavoz().globo_actual()
	assert_not_null(globo)
	assert_eq(globo.texto(), "Uno")


func test_la_pausa_no_muestra_globo_y_deja_a_todos_quietos() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	for i in 3:
		novena.avanzar(2.0)
	assert_true(novena.en_pausa())
	for elfo: Elfo in novena.elfos:
		assert_eq(elfo.animacion(), &"quieto")


func test_la_novena_avanza_al_cumplirse_el_tiempo() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	novena.avanzar(2.0)
	assert_gt(novena.indice_actual(), 0)


func test_ejecutar_al_iniciar_la_arranca_sola() -> void:
	var novena := ESCENA.instantiate() as Novena
	novena.fecha = FECHA_NOVENA
	add_child_autofree(novena)
	assert_true(novena.corriendo())
	assert_eq(novena.elfos[0].animacion(), &"rezar")


func test_la_zona_esta_en_el_grupo_de_interactuables_y_es_detectable() -> void:
	var novena := _crear()
	var zona := _zona(novena)
	assert_true(zona.is_in_group("interactuables"))
	assert_true(zona.get_collision_layer_value(3))
	assert_true(zona.has_method("interactuar"))
	assert_not_null(zona.get_node("CollisionShape2D") as CollisionShape2D)


func test_interactuar_hace_que_un_elfo_de_la_bienvenida() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	assert_true(_zona(novena).call("interactuar") as bool)
	assert_eq(novena.elfo_de_bienvenida().globo_actual().texto(), "¡Bienvenido!")


func test_saludar_en_plena_novena_no_cambia_el_paso() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	novena.avanzar(2.0)
	_zona(novena).call("interactuar")
	assert_eq(novena.indice_actual(), 1)


func test_saludar_en_la_pausa_empieza_el_siguiente_villancico() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	for i in 3:
		novena.avanzar(2.0)
	assert_true(novena.en_pausa())
	_zona(novena).call("interactuar")
	assert_false(novena.en_pausa())
	assert_eq(novena.indice_actual(), 2)
	assert_eq(novena.guion.pasos[2].etapa, PasoNovena.ETAPA_VILLANCICOS)
	assert_eq(novena.elfos[1].animacion(), &"aplaudir")


func test_el_jugador_frente_a_la_novena_pulsa_interactuar_y_recibe_la_bienvenida() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	var jugador := ESCENA_JUGADOR.instantiate() as Jugador
	jugador.position = novena.to_global(Vector2(0, 74))
	add_child_autofree(jugador)
	jugador.mirar_hacia(Vector2.UP)
	await wait_physics_frames(3)
	assert_true(jugador.interactuar())
	assert_eq(novena.elfo_de_bienvenida().globo_actual().texto(), "¡Bienvenido!")


func test_el_jugador_lejos_de_la_novena_no_interactua() -> void:
	var novena := _crear()
	var jugador := ESCENA_JUGADOR.instantiate() as Jugador
	jugador.position = novena.to_global(Vector2(0, 400))
	add_child_autofree(jugador)
	await wait_physics_frames(3)
	assert_false(jugador.interactuar())


func test_la_bienvenida_la_da_un_elfo_distinto_del_portavoz_del_paso() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	_zona(novena).call("interactuar")
	assert_ne(novena.elfo_de_bienvenida(), novena.portavoz())
	assert_eq(novena.portavoz().globo_actual().texto(), "Uno", "no pisa la frase del paso")
	assert_eq(novena.elfo_de_bienvenida().globo_actual().texto(), "¡Bienvenido!")


func test_la_bienvenida_tambien_esquiva_al_hablante_de_un_paso_individual() -> void:
	var guion := _guion_corto()
	guion.elfo_bienvenida = 1
	var novena := _crear(guion)
	novena.iniciar()
	novena.avanzar(2.0)
	novena.avanzar(2.0)
	_zona(novena).call("interactuar")
	assert_eq(novena.elfos[1].globo_actual().texto(), "Tres")
	assert_ne(novena.elfo_de_bienvenida(), novena.elfos[1])
	assert_eq(novena.elfo_de_bienvenida().globo_actual().texto(), "¡Bienvenido!")


func test_el_elfo_de_bienvenida_sigue_el_guion_si_no_choca() -> void:
	var guion := _guion_corto()
	guion.elfo_bienvenida = 3
	var novena := _crear(guion)
	novena.iniciar()
	assert_eq(novena.elfo_de_bienvenida(), novena.elfos[3])


func test_la_duracion_sobrante_de_un_paso_se_arrastra_al_siguiente() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	novena.avanzar(2.5)
	assert_eq(novena.indice_actual(), 1)
	novena.avanzar(1.4)
	assert_eq(novena.indice_actual(), 1, "al paso le quedaban 1.5 s")
	novena.avanzar(0.2)
	assert_eq(novena.indice_actual(), 2)


func test_reiniciar_la_novena_no_hereda_tiempo_del_ciclo_anterior() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	novena.avanzar(2.5)
	novena.iniciar()
	novena.avanzar(1.9)
	assert_eq(novena.indice_actual(), 0)


func test_saludar_en_la_pausa_no_hereda_el_tiempo_de_la_pausa() -> void:
	var novena := _crear(_guion_corto())
	novena.iniciar()
	for i in 3:
		novena.avanzar(2.0)
	novena.avanzar(1.5)
	_zona(novena).call("interactuar")
	novena.avanzar(1.9)
	assert_eq(novena.indice_actual(), 2, "el villancico dura sus 2 s completos")
