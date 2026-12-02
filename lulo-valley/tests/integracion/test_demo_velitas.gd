extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_velitas.tscn")
const ESPERA_MAXIMA: float = 90.0
const ACELERACION_DE_PRUEBA: float = 4.0
const ZOOM_ESPERADO: Vector2 = Vector2(2.5, 2.5)


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoVelitas:
	var demo := ESCENA.instantiate() as DemoVelitas
	demo.ritmo = 0.0
	demo.aceleracion = ACELERACION_DE_PRUEBA
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_usa_la_granja_real_con_zoom_y_narracion() -> void:
	var demo := _demo(false)
	assert_not_null(demo.get_node("Granja/GestorEventos") as GestorEventos)
	assert_eq((demo.get_node("Granja/Jugador/Camera2D") as Camera2D).zoom, ZOOM_ESPERADO)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_al_salir_la_demo_restaura_modo_y_fecha_forzada() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var demo := _demo(false)
	demo.free()
	assert_eq(TemporadaNavidad.modo, TemporadaNavidad.Modo.DESACTIVADA)
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())


func test_la_demo_siembra_algunas_parcelas_al_empezar() -> void:
	var demo := _demo(false)
	assert_gt(demo.parcelas_sembradas, 0)


func test_la_demo_no_depende_de_la_fecha_real_para_el_camino() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	var demo := _demo(true)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_true(demo.vio_camino, "en diciembre se ve el camino y no el cultivo")


func test_la_demo_muestra_el_reto_completo_y_vuelve_el_cultivo() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_true(demo.vio_camino, "diciembre: camino en lugar del cultivo")
	assert_true(demo.hubo_velitas, "el evento arrancó solo a las 18:00")
	assert_true(demo.hubo_aviso, "un elfo avisó que se perdieron las velitas")
	assert_eq(demo.velitas_recogidas, 10, "el jugador recogió las diez al pasarles cerca o con E")
	assert_gte(demo.entregas_hechas, 2, "la entrega es incremental: al menos dos viajes")
	assert_eq(demo.encendidas_por_elfos, 10, "los elfos prendieron las diez")
	assert_true(demo.hubo_mensaje, "apareció el mensaje festivo")
	assert_true(demo.elfos_celebraron, "los elfos celebraron")
	assert_true(demo.volvio_el_cultivo, "fuera de temporada vuelve el cultivo")
	assert_true(demo.parcelas_conservadas, "las parcelas siguen tal como estaban")
