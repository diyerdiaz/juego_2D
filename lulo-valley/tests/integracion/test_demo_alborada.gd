extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_alborada.tscn")
const ESPERA_MAXIMA: float = 90.0
const ZOOM_ESPERADO: Vector2 = Vector2(2.4, 2.4)


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoAlborada:
	var demo := ESCENA.instantiate() as DemoAlborada
	demo.ritmo = 0.0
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


func test_la_demo_muestra_el_reto_completo() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_true(demo.hubo_aviso, "un elfo avisó que faltan las cervezas")
	assert_eq(demo.cervezas_recogidas, 4, "recogió las 4 en la mesa")
	assert_true(demo.cruzo_la_linea, "al cruzar el bosque hubo emboscada")
	assert_true(demo.hubo_robo, "Los Gruñones se las llevaron y huyeron")
	assert_eq(demo.recuperadas, 4, "las 4 se recuperaron")
	assert_eq(demo.entregadas, 4, "las 4 se entregaron a los elfos")
	assert_true(demo.elfos_brindaron, "los elfos brindaron")
	assert_true(demo.hubo_polvora, "hubo pólvora")
	assert_true(demo.evento_termino, "el evento terminó y no quedó nada suelto")
