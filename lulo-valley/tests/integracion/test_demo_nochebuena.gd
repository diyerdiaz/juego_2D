extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_nochebuena.tscn")
const TEXTOS: DatosNochebuena = preload("res://datos/eventos/celebraciones/nochebuena_textos.tres")
const ESPERA_MAXIMA: float = 150.0
const ACELERACION_DE_PRUEBA: float = 5.0
const ZOOM_ESPERADO: Vector2 = Vector2(2.2, 2.2)


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoNochebuena:
	var demo := ESCENA.instantiate() as DemoNochebuena
	demo.aceleracion = ACELERACION_DE_PRUEBA
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_usa_la_granja_real_con_zoom_y_narracion() -> void:
	var demo := _demo(false)
	assert_not_null(demo.get_node("Granja/GestorEventos") as GestorEventos)
	assert_eq((demo.get_node("Granja/Jugador/Camera2D") as Camera2D).zoom, ZOOM_ESPERADO)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_al_salir_la_demo_restaura_modo_y_fecha_forzada() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var demo := _demo(false)
	demo.free()
	assert_eq(TemporadaNavidad.modo, TemporadaNavidad.Modo.DESACTIVADA)
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())


func test_la_demo_arranca_antes_de_medianoche_el_24_de_diciembre() -> void:
	var demo := _demo(false)
	assert_eq(TemporadaNavidad.fecha_forzada["month"] as int, 12)
	assert_eq(TemporadaNavidad.fecha_forzada["day"] as int, 24)
	assert_lt(EstadoJuego.calendario.minutos_del_dia, 24 * 60)
	assert_false(demo.llego_papa_noel)


func test_la_demo_cuenta_la_nochebuena_completa() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_true(demo.llego_papa_noel, "el evento arrancó solo a las 12 de la noche")
	assert_false(demo.textos_con_el_cartel_visible.is_empty(), "el cartel salió primero")
	assert_false(demo.textos_con_el_cartel_visible.has(DemoNochebuena.TEXTO_PAPA_NOEL))
	assert_false(demo.cartel_visible_al_llegar_papa_noel, "Papá Noel llegó tras el cartel")
	assert_eq(demo.texto_al_llegar_papa_noel, DemoNochebuena.TEXTO_PAPA_NOEL)
	assert_true(demo.dejo_regalos, "Papá Noel dejó los regalos")
	assert_true(demo.saludo_papa_noel, "Papá Noel dijo su saludo")
	assert_string_contains(demo.narracion_del_saludo, TEXTOS.saludo_papa_noel)
	assert_true(demo.robaron_los_regalos, "los Gruñones los robaron")
	assert_eq(demo.recuperados, TEXTOS.cantidad_regalos, "el jugador recuperó los 4")
	assert_gte(demo.capturas_del_jugador, 1, "el jugador atrapó a alguno por su cuenta")
	assert_true(demo.hubo_mensaje_de_victoria)
	assert_true(demo.amanecio)
	assert_eq(demo.frases_de_los_elfos.size(), TEXTOS.cantidad_regalos)
	for frase in demo.frases_de_los_elfos:
		assert_has(TEXTOS.frases_regalo, frase)
	assert_true(demo.evento_termino)
	assert_true(demo.paso_al_dia_siguiente, "al terminar la noche empieza el día 2")
