extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_ropa_navidad.tscn")
const ESPERA_MAXIMA: float = 60.0
const ZOOM_ESPERADO: Vector2 = Vector2(3, 3)
const MES_DICIEMBRE: int = 12
const MES_JULIO: int = 7
const CAMINATAS: Array[StringName] = [
	&"caminar_derecha", &"caminar_abajo", &"caminar_izquierda", &"caminar_arriba"
]


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoRopaNavidad:
	var demo := ESCENA.instantiate() as DemoRopaNavidad
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_usa_la_granja_real_en_diciembre_con_zoom_y_narracion() -> void:
	var demo := _demo(false)
	assert_true(TemporadaNavidad.esta_activa(), "empieza en diciembre")
	assert_eq(TemporadaNavidad.fecha_o_sistema()["month"] as int, MES_DICIEMBRE)
	assert_eq((demo.get_node("Granja/Jugador/Camera2D") as Camera2D).zoom, ZOOM_ESPERADO)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_al_salir_la_demo_restaura_modo_y_fecha_forzada() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var demo := _demo(false)
	demo.free()
	assert_eq(TemporadaNavidad.modo, TemporadaNavidad.Modo.DESACTIVADA)
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())


func test_camina_en_las_cuatro_direcciones_y_usa_la_herramienta_con_ropa_navidena() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	for animacion: StringName in CAMINATAS:
		assert_has(demo.animaciones_navidenas, animacion)
	assert_has(demo.animaciones_navidenas, &"usar_abajo")
	assert_true(demo.siempre_vestido_de_navidad, "la ropa navideña no se perdió en diciembre")


func test_en_julio_vuelve_la_ropa_normal() -> void:
	var demo := _demo(true)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_true(demo.ropa_normal_en_julio, "tras forzar julio lleva la ropa normal")
	assert_eq(TemporadaNavidad.fecha_o_sistema()["month"] as int, MES_JULIO)
