extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_navidad_granja.tscn")
const ESPERA_MAXIMA: float = 60.0
const ZOOM_ESPERADO: Vector2 = Vector2(2, 2)


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoNavidadGranja:
	var demo := ESCENA.instantiate() as DemoNavidadGranja
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_usa_la_granja_real_con_navidad_forzada_zoom_2_y_narracion() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var demo := _demo(false)
	assert_true(TemporadaNavidad.esta_activa(), "la demo fuerza la Navidad")
	assert_not_null(demo.get_node("Granja/Casa") as Node2D)
	assert_true((demo.get_node("Granja/Novena") as Novena).esta_activa())
	assert_eq((demo.get_node("Granja/Jugador/Camera2D") as Camera2D).zoom, ZOOM_ESPERADO)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_al_salir_la_demo_restaura_el_modo_de_temporada() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var demo := _demo(false)
	demo.free()
	assert_eq(TemporadaNavidad.modo, TemporadaNavidad.Modo.DESACTIVADA)


func test_la_demo_sale_de_casa_pasa_por_el_arbol_llega_a_la_novena_y_recibe_la_bienvenida() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_true(demo.ruta_completa, "alcanzó cada punto de la ruta sin atascarse")
	assert_true(demo.paso_junto_al_arbol, "pasó junto al árbol de Navidad")
	assert_true(demo.salio_por_el_porton, "salió por el portón")
	assert_true(demo.llego_a_la_novena, "siguió el sendero hasta la novena")
	assert_true(demo.recibio_la_bienvenida, "los elfos le dieron la bienvenida")
