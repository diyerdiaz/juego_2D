extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_eventos_1.tscn")
const ESPERA_MAXIMA: float = 60.0
const ZOOM_ESPERADO: Vector2 = Vector2(2, 2)


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoEventos1:
	var demo := ESCENA.instantiate() as DemoEventos1
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_usa_la_granja_real_con_zoom_2_y_narracion() -> void:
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


func test_la_demo_anochece_hace_la_alborada_y_salta_al_anio_nuevo() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_true(demo.llego_la_noche, "el ciclo llegó a la noche")
	assert_true(demo.hubo_alborada, "la alborada se lanzó sola a las 20:00")
	assert_true(demo.elfos_esperaban, "los elfos esperaban sus cervezas")
	assert_true(demo.elfo_pidio_cervezas, "E con las manos vacías: un elfo pide las cervezas")
	assert_true(demo.hubo_anio_nuevo, "la vista previa lanzó el año nuevo")
	assert_true(demo.anio_en_el_cielo, "el año calculado quedó escrito en el cielo")
