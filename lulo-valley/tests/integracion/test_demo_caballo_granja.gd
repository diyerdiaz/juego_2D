extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_caballo_granja.tscn")
const ESPERA_MAXIMA: float = 60.0
const ZOOM_ESPERADO: Vector2 = Vector2(2, 2)


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoCaballoGranja:
	var demo := ESCENA.instantiate() as DemoCaballoGranja
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_reutiliza_la_granja_con_narracion_y_zoom_2() -> void:
	var demo := _demo(false)
	assert_not_null(demo.get_node("Granja/Caballo") as Caballo)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)
	assert_eq((demo.get_node("Granja/Jugador/Camera2D") as Camera2D).zoom, ZOOM_ESPERADO)


func test_la_demo_monta_sale_por_el_porton_galopa_al_bosque_y_vuelve() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_true(demo.monto_el_caballo, "montó el caballo")
	assert_true(demo.salio_por_el_porton, "salió del lote galopando")
	assert_true(demo.llego_al_bosque, "siguió el sendero hacia el bosque")
	assert_true(demo.volvio_al_lote, "volvió y desmontó dentro de la cerca")
	var jugador := demo.get_node("Granja/Jugador") as Jugador
	assert_false(jugador.esta_entregado())
