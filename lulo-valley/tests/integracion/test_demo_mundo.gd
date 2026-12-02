extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_mundo.tscn")
const ESPERA_MAXIMA: float = 60.0
const FECHA_SIN_TEMPORADA: Dictionary = {"year": 2026, "month": 7, "day": 4}


func before_each() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_SIN_TEMPORADA
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func test_la_demo_reutiliza_la_granja_y_narra() -> void:
	var demo := ESCENA.instantiate() as DemoMundo
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = false
	add_child_autofree(demo)
	assert_not_null(demo.get_node("Granja/Jugador") as Jugador)
	assert_not_null(demo.get_node("Granja/Cerramiento") as Cerramiento)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_la_demo_choca_con_la_cerca_sale_por_el_porton_y_entra_al_bosque() -> void:
	var demo := ESCENA.instantiate() as DemoMundo
	demo.ritmo = 0.0
	demo.salir_al_terminar = false
	watch_signals(demo)
	add_child_autofree(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_true(demo.choco_con_la_cerca, "el jugador fue detenido por la cerca")
	assert_true(demo.paso_por_detras_de_la_copa, "cruzó por detrás de un árbol")
	var bosque := demo.get_node("Granja/BosqueEste") as Bosque
	var baldosa := Vector2i((demo.get_node("Granja/Jugador") as Jugador).position / 32.0)
	assert_true(bosque.area.has_point(baldosa), "terminó dentro del bosque")
