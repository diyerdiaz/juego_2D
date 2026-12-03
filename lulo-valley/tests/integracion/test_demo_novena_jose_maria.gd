extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_novena_jose_maria.tscn")
const ESPERA_MAXIMA: float = 120.0
const ZOOM_ESPERADO: Vector2 = Vector2(2.4, 2.4)
const FECHA_ESPERADA: Dictionary = {"year": 2026, "month": 12, "day": 16}


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	Engine.time_scale = 1.0
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoNovenaJoseMaria:
	var demo := ESCENA.instantiate() as DemoNovenaJoseMaria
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
	assert_eq(TemporadaNavidad.fecha_forzada, FECHA_ESPERADA)


func test_al_salir_la_demo_restaura_modo_fecha_forzada_y_velocidad() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var demo := _demo(false)
	demo.free()
	assert_eq(TemporadaNavidad.modo, TemporadaNavidad.Modo.DESACTIVADA)
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())
	assert_eq(Engine.time_scale, 1.0)


func test_la_demo_muestra_la_noche_completa() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_true(demo.hubo_aviso, "José avisó al empezar")
	assert_gt(demo.grunones_salieron, 0, "salieron Gruñones")
	assert_true(demo.se_asustaron, "los peregrinos se detuvieron asustados")
	assert_eq(demo.atrapados, demo.grunones_salieron, "el jugador atrapó a todos")
	assert_true(demo.llegaron, "llegaron a la novena")
	assert_eq(demo.versos_cantados, demo.total_versos, "se cantaron todos los versos")
	assert_lte(demo.maximo_de_globos, 1, "nunca hubo dos globos a la vez")
	assert_true(demo.evento_termino, "el evento terminó y no quedó nada suelto")
	assert_false(demo.novena_en_espera, "la novena volvió a su guion")
