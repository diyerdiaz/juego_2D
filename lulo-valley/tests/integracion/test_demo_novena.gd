extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_novena.tscn")


func _crear(ejecutar: bool) -> DemoNovena:
	var demo := ESCENA.instantiate() as DemoNovena
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	demo.velocidad_novena = 20.0
	return demo


func test_la_demo_es_un_prado_de_noche_con_la_novena_forzada() -> void:
	var demo := _crear(false)
	add_child_autofree(demo)
	var tinte := demo.get_node("TinteNoche") as CanvasModulate
	assert_not_null(tinte)
	assert_lt(tinte.color.r, 0.6)
	assert_gt(tinte.color.b, tinte.color.r, "azulado")
	var novena := demo.get_node("Novena") as Novena
	assert_true(novena.esta_activa())
	assert_eq(novena.elfos.size(), 6)
	assert_not_null(demo.get_node("Jugador") as Jugador)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_la_demo_completa_los_elfos_cantan_y_el_jugador_recibe_la_bienvenida() -> void:
	var demo := _crear(true)
	var novena := demo.get_node("Novena") as Novena
	watch_signals(novena)
	watch_signals(demo)
	add_child_autofree(demo)
	await wait_for_signal(demo.demo_terminada, 40.0)
	assert_signal_emitted(demo, "demo_terminada")
	assert_signal_emit_count(novena, "bienvenida_dada", 1)
