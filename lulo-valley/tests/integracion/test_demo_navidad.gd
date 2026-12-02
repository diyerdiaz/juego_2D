extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_navidad.tscn")


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func _demo() -> DemoNavidad:
	var demo := ESCENA.instantiate() as DemoNavidad
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = false
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_reune_casa_decoracion_clima_jugador_y_narracion() -> void:
	var demo: DemoNavidad = _demo()
	assert_not_null(demo.get_node("Casa") as StaticBody2D)
	assert_not_null(demo.get_node("DecoracionNavidad") as Node2D)
	assert_not_null(demo.get_node("Jugador") as Jugador)
	assert_not_null(demo.get_node("Camera2D/ClimaNavidad") as ClimaNavidad)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)
	assert_not_null(demo.get_node("Fondo") as Sprite2D)


func test_la_decoracion_comparte_el_origen_de_la_casa() -> void:
	var demo: DemoNavidad = _demo()
	var casa := demo.get_node("Casa") as Node2D
	var decoracion := demo.get_node("DecoracionNavidad") as Node2D
	assert_eq(decoracion.position, casa.position)


func test_la_demo_fuerza_la_navidad_mientras_esta_en_el_arbol() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var demo: DemoNavidad = _demo()
	assert_true(TemporadaNavidad.esta_activa())
	assert_true((demo.get_node("DecoracionNavidad/ArbolNavidad") as Node2D).visible)
	remove_child(demo)
	assert_eq(TemporadaNavidad.modo, TemporadaNavidad.Modo.DESACTIVADA)
	demo.free()


func test_el_guion_completo_lanza_dos_rafagas_y_termina() -> void:
	var demo := ESCENA.instantiate() as DemoNavidad
	demo.ritmo = 0.0
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	var clima := demo.get_node("Camera2D/ClimaNavidad") as ClimaNavidad
	watch_signals(clima)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, 20.0)
	assert_signal_emitted(demo, "demo_terminada")
	assert_signal_emit_count(clima, "rafaga_iniciada", 2)


func test_el_jugador_recorre_la_escena_hacia_la_derecha() -> void:
	var demo := ESCENA.instantiate() as DemoNavidad
	demo.ritmo = 0.05
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	var jugador := demo.get_node("Jugador") as Jugador
	var inicio: float = jugador.position.x
	await wait_for_signal(demo.demo_terminada, 20.0)
	assert_gt(jugador.position.x, inicio + 50.0)


func test_si_la_demo_sale_del_arbol_el_guion_se_corta_sin_terminar() -> void:
	var demo := ESCENA.instantiate() as DemoNavidad
	demo.ritmo = 0.0
	demo.salir_al_terminar = false
	add_child(demo)
	watch_signals(demo)
	await wait_physics_frames(2)
	remove_child(demo)
	await wait_seconds(0.5)
	assert_signal_not_emitted(demo, "demo_terminada")
	demo.free()
