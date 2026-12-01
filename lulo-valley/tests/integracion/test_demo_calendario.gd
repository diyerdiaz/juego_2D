extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_calendario.tscn")


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func test_la_demo_reutiliza_las_piezas_del_juego() -> void:
	var demo := ESCENA.instantiate() as DemoCalendario
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = false
	add_child_autofree(demo)
	assert_not_null(demo.get_node("Jugador") as Jugador)
	assert_not_null(demo.get_node("CampoCultivo") as CampoCultivo)
	assert_not_null(demo.get_node("HUD") as Hud)
	assert_not_null(demo.get_node("RelojMundo") as RelojMundo)
	assert_not_null(demo.get_node("TransicionDormir") as TransicionDormir)
	assert_not_null(demo.get_node("Casa/Puerta") as Puerta)
	assert_not_null(demo.get_node("Interior/Cama") as Cama)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_el_multiplicador_acelera_solo_el_reloj_de_la_demo() -> void:
	var demo := ESCENA.instantiate() as DemoCalendario
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = false
	demo.multiplicador_reloj = 77.0
	add_child_autofree(demo)
	assert_eq((demo.get_node("RelojMundo") as RelojMundo).multiplicador, 77.0)


func test_la_demo_completa_entra_duerme_sale_y_la_planta_crece() -> void:
	var demo := ESCENA.instantiate() as DemoCalendario
	demo.ritmo = 0.0
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	var vista := (demo.get_node("CampoCultivo") as CampoCultivo).get_child(0) as ParcelaVista
	await wait_for_signal(demo.demo_terminada, 60.0)
	assert_eq(EstadoJuego.calendario.dia, 2)
	assert_eq(vista.parcela.etapa, Parcela.Etapa.GERMINACION)
	assert_false(vista.parcela.humeda, "la tierra se secó")
	assert_false(get_tree().paused)
	var jugador := demo.get_node("Jugador") as Jugador
	assert_lt(jugador.global_position.x, 1000.0, "el jugador volvió al exterior")
	var etiqueta := demo.get_node("HUD/%EtiquetaCalendario") as Label
	assert_string_contains(etiqueta.text, "Día 2")

