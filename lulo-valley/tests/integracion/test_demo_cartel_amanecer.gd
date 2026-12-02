extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_cartel_amanecer.tscn")
const ESPERA_MAXIMA: float = 150.0
const ACELERACION_DE_PRUEBA: float = 5.0
const CARTELES_ESPERADOS: Array[String] = [
	"7 de diciembre - Día de las velitas",
	"16 al 24 de diciembre - Novena de aguinaldos",
	"24 de diciembre - Nochebuena",
]


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _demo(ejecutar: bool) -> DemoCartelAmanecer:
	var demo := ESCENA.instantiate() as DemoCartelAmanecer
	demo.aceleracion = ACELERACION_DE_PRUEBA
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_reutiliza_la_granja_con_su_cartel() -> void:
	var demo := _demo(false)
	assert_not_null(demo.get_node("Granja/CartelEvento") as CartelEvento)
	assert_not_null(demo.get_node("Granja/GestorEventos") as GestorEventos)


func test_la_demo_muestra_los_carteles_y_la_noche_con_amanecer_rapido() -> void:
	var demo := _demo(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, ESPERA_MAXIMA)
	assert_signal_emitted(demo, "demo_terminada")
	assert_eq(demo.carteles_vistos, CARTELES_ESPERADOS)
	assert_eq(demo.recuperados, 4)
	assert_true(demo.amanecio)
	assert_true(demo.evento_termino)
	assert_true(demo.paso_al_dia_siguiente)
