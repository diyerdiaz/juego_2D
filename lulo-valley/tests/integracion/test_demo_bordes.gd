extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_bordes.tscn")
const ESPERA_MAXIMA: float = 30.0


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoBordes:
	var demo := ESCENA.instantiate() as DemoBordes
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_reutiliza_la_granja_con_narracion() -> void:
	var demo := _demo(false)
	assert_not_null(demo.get_node("Granja/BordesMapa") as BordesMapa)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_la_demo_camina_hacia_los_bordes_y_se_detiene_dentro() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_true(demo.llego_al_borde_sur, "llegó al borde sur")
	assert_true(demo.llego_al_borde_oeste, "llegó al borde oeste")
	assert_true(demo.sigue_dentro, "nunca salió del mapa")
