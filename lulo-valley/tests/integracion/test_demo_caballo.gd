extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_caballo.tscn")


func _crear(ejecutar: bool) -> DemoCaballo:
	var demo := ESCENA.instantiate() as DemoCaballo
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_tiene_caballo_jugador_y_narracion() -> void:
	var demo := _crear(false)
	assert_not_null(demo.get_node("Caballo") as Caballo)
	assert_not_null(demo.get_node("Jugador") as Jugador)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_la_demo_completa_monta_cabalga_y_desmonta() -> void:
	var demo := _crear(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, 30.0)
	assert_signal_emitted(demo, "demo_terminada")
	var caballo := demo.get_node("Caballo") as Caballo
	var jugador := demo.get_node("Jugador") as Jugador
	assert_false(caballo.tiene_jinete())
	assert_false(jugador.esta_entregado())
	assert_gt(demo.galopes_vistos, 1)
