extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_agricultura.tscn")


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()
	Input.action_release("mover_derecha")


func test_la_demo_usa_jugador_campo_y_narracion() -> void:
	var demo := ESCENA.instantiate() as DemoAgricultura
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = false
	add_child_autofree(demo)
	assert_not_null(demo.get_node("Jugador") as Jugador)
	assert_not_null(demo.get_node("CampoCultivo") as CampoCultivo)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_la_demo_completa_lleva_la_primera_parcela_hasta_la_cosecha() -> void:
	var demo := ESCENA.instantiate() as DemoAgricultura
	demo.ritmo = 0.0
	demo.salir_al_terminar = false
	watch_signals(demo)
	add_child_autofree(demo)
	await wait_for_signal(demo.demo_terminada, 20.0)
	assert_signal_emitted(demo, "demo_terminada")
	var campo := demo.get_node("CampoCultivo") as CampoCultivo
	var vista := campo.get_child(0) as ParcelaVista
	assert_eq(vista.parcela.etapa, Parcela.Etapa.LISTA_PARA_COSECHA)
