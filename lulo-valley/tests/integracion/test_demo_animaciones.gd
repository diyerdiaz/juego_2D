extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_animaciones.tscn")


func after_each() -> void:
	EstadoJuego.nueva_partida()


func test_la_demo_usa_al_jugador_animado_y_la_narracion() -> void:
	var demo := ESCENA.instantiate() as DemoAnimaciones
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = false
	add_child_autofree(demo)
	assert_not_null(demo.get_node("Jugador/AnimatedSprite2D") as AnimatedSprite2D)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_la_demo_completa_camina_se_detiene_y_usa_la_azada() -> void:
	var demo := ESCENA.instantiate() as DemoAnimaciones
	demo.ritmo = 0.0
	demo.salir_al_terminar = false
	watch_signals(demo)
	add_child_autofree(demo)
	await wait_for_signal(demo.demo_terminada, 30.0)
	assert_signal_emitted(demo, "demo_terminada")
	var campo := demo.get_node("CampoCultivo") as CampoCultivo
	var vista := campo.get_child(0) as ParcelaVista
	assert_ne(vista.parcela.etapa, Parcela.Etapa.SIN_PREPARAR)
	var jugador := demo.get_node("Jugador") as Jugador
	await wait_until(func() -> bool: return not jugador.movimiento_bloqueado, 2.0)
	assert_false(jugador.movimiento_bloqueado)
