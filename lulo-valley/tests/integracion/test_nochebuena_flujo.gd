extends BaseTestNochebuena

const PUERTA: Rect2 = Rect2(-16, 12, 32, 40)
const AREA_DE_LA_CASA: Rect2 = Rect2(-120, 20, 240, 90)


func test_la_escena_es_un_evento_festivo_con_elfos_y_textos() -> void:
	assert_true(evento is EventoFestivo)
	assert_not_null(evento.datos)
	assert_true(evento.datos.es_valido())


func test_al_iniciar_llega_papa_noel_y_todavia_no_hay_regalos_ni_marcador() -> void:
	evento.iniciar()
	assert_not_null(evento.papa_noel)
	assert_eq(evento.regalos.size(), 0)
	assert_false(evento.marcador_visible())
	assert_true(evento.elfos.is_empty(), "los elfos llegan al amanecer")


func test_aterriza_y_deja_cuatro_regalos_de_colores_distintos_junto_a_la_casa() -> void:
	evento.iniciar()
	await esperar_a(func() -> bool: return evento.regalos.size() == TEXTOS.cantidad_regalos)
	var colores: Dictionary = {}
	for regalo: Regalo in evento.regalos:
		colores[regalo.indice] = true
		assert_true(AREA_DE_LA_CASA.has_point(regalo.position), "%s" % regalo.position)
		assert_false(PUERTA.has_point(regalo.position), "no tapa la puerta")
	assert_eq(colores.size(), TEXTOS.cantidad_regalos)


func test_los_regalos_quedan_registrados_en_la_casa() -> void:
	evento.iniciar()
	await esperar_a(func() -> bool: return evento.regalos.size() == TEXTOS.cantidad_regalos)
	assert_eq(evento.persecucion.recuperados(), 0)
	assert_eq(evento.persecucion.pendientes(), 0)


func test_papa_noel_se_despide_con_su_saludo_en_un_globo() -> void:
	evento.iniciar()
	var trineo: TrineoPapaNoel = evento.papa_noel
	await esperar_a(func() -> bool: return trineo.globo_actual() != null)
	assert_eq(trineo.globo_actual().texto(), "JO, JO, JO ¡FELIZ NAVIDAD!, HO, HO, HO")


func test_papa_noel_se_va_volando_y_desaparece_de_la_escena() -> void:
	evento.iniciar()
	await esperar_a(func() -> bool: return evento.regalos.size() == TEXTOS.cantidad_regalos)
	await esperar_a(func() -> bool: return evento.papa_noel == null)
	assert_null(evento.papa_noel)


func test_despues_llegan_cuatro_grunones_y_cada_uno_roba_un_regalo() -> void:
	watch_signals(evento)
	await llegar_a_la_persecucion()
	assert_eq(evento.grunones.size(), TEXTOS.cantidad_regalos)
	assert_signal_emit_count(evento, "regalo_robado", TEXTOS.cantidad_regalos)
	var robados: Dictionary = {}
	for grunon: Grunon in evento.grunones:
		assert_true(grunon.lleva_regalo())
		robados[grunon.regalo_llevado().indice] = true
	assert_eq(robados.size(), TEXTOS.cantidad_regalos, "cada uno, un regalo distinto")


func test_los_grunones_tienen_pelaje_distinto() -> void:
	await llegar_a_la_persecucion()
	var variantes: Dictionary = {}
	for grunon: Grunon in evento.grunones:
		variantes[grunon.variante] = true
	assert_eq(variantes.size(), TEXTOS.cantidad_regalos)


func test_al_empezar_el_robo_aparece_el_marcador_con_la_mision() -> void:
	await llegar_a_la_persecucion()
	assert_true(evento.marcador_visible())
	assert_eq(evento.texto_contador(), "Regalos recuperados: 0/4")
	assert_eq(evento.texto_mensaje(), TEXTOS.mensaje_mision)


func test_los_grunones_se_mueven_dentro_de_la_zona_de_la_granja() -> void:
	await llegar_a_la_persecucion()
	await wait_physics_frames(30)
	for grunon: Grunon in evento.grunones:
		assert_true(
			evento.zona_grunones.grow(1.0).has_point(grunon.position), "%s" % grunon.position
		)


func test_acelerar_multiplica_el_ritmo_de_todo_el_evento() -> void:
	var antes: float = evento.ritmo()
	evento.acelerar(2.0)
	assert_eq(evento.ritmo(), antes * 2.0)


func test_si_papa_noel_ya_no_esta_al_irse_no_falla_ni_suelta_grunones() -> void:
	evento.iniciar()
	evento.amanecer()
	evento.call("_al_irse_papa_noel")
	await wait_seconds(0.3)
	assert_true(evento.grunones.is_empty())
