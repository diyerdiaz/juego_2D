extends GutTest

const ESCENA: PackedScene = preload("res://scenes/demo/demo_cosecha.tscn")
const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")
const COLUMNAS_DEL_CAMPO: int = 6


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()
	Input.action_release("mover_abajo")


func test_la_demo_reutiliza_las_piezas_del_juego() -> void:
	var demo := ESCENA.instantiate() as DemoCosecha
	demo.ritmo = 0.0
	demo.ejecutar_al_iniciar = false
	add_child_autofree(demo)
	assert_not_null(demo.get_node("Jugador") as Jugador)
	assert_not_null(demo.get_node("CampoCultivo") as CampoCultivo)
	assert_not_null(demo.get_node("HUD") as Hud)
	assert_not_null(demo.get_node("CapaInventario/InventarioUi") as InventarioUi)
	assert_not_null(demo.get_node("Narracion/Texto") as Label)


func test_la_demo_completa_cosecha_siembra_y_vuelve_a_cosechar() -> void:
	var demo := ESCENA.instantiate() as DemoCosecha
	demo.ritmo = 0.0
	demo.salir_al_terminar = false
	watch_signals(demo)
	add_child_autofree(demo)
	await wait_for_signal(demo.demo_terminada, 30.0)
	assert_signal_emitted(demo, "demo_terminada")
	var inventario: Inventario = EstadoJuego.inventario
	assert_eq(inventario.cantidad_de(LULO.item_cosecha), 6, "dos cosechas de 3")
	assert_eq(inventario.cantidad_de(LULO.item_semilla), 9, "una semilla sembrada")
	var campo := demo.get_node("CampoCultivo") as CampoCultivo
	var cosechada := campo.get_child(0) as ParcelaVista
	assert_eq(cosechada.parcela.planta.indice_etapa, LULO.indice_etapa_tras_cosecha)
	var sembrada := campo.get_child(COLUMNAS_DEL_CAMPO) as ParcelaVista
	assert_not_null(sembrada.parcela.cultivo)
