extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_crecimiento.tscn")
const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _crear(ejecutar: bool) -> DemoCrecimiento:
	var demo := ESCENA.instantiate() as DemoCrecimiento
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = ejecutar
	demo.salir_al_terminar = false
	add_child_autofree(demo)
	return demo


func test_la_demo_reutiliza_la_parcela_y_muestra_etiquetas() -> void:
	var demo := _crear(false)
	assert_not_null(demo.get_node("ParcelaBienCuidada") as ParcelaVista)
	assert_not_null(demo.get_node("ParcelaDescuidada") as ParcelaVista)
	assert_eq((demo.get_node("Interfaz/TituloBienCuidada") as Label).text, "Bien cuidada")
	assert_eq((demo.get_node("Interfaz/TituloDescuidada") as Label).text, "Descuidada")
	assert_not_null(demo.get_node("Interfaz/Narracion") as Label)


func test_la_demo_completa_madura_la_cuidada_y_mata_la_descuidada() -> void:
	var demo := _crear(true)
	watch_signals(demo)
	await wait_for_signal(demo.demo_terminada, 30.0)
	assert_signal_emitted(demo, "demo_terminada")
	var cuidada := demo.get_node("ParcelaBienCuidada") as ParcelaVista
	var descuidada := demo.get_node("ParcelaDescuidada") as ParcelaVista
	assert_true(cuidada.parcela.puede_cosechar())
	assert_eq(cuidada.parcela.planta.estado, Planta.Estado.SANA)
	assert_eq(descuidada.parcela.planta.estado, Planta.Estado.MUERTA)


func test_la_demo_pasa_por_las_siete_etapas_de_la_planta_cuidada() -> void:
	var demo := _crear(true)
	await wait_for_signal(demo.demo_terminada, 30.0)
	assert_eq(demo.etapas_vistas_en_la_cuidada(), LULO.etapas.size())
