extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const FECHA_SIN_TEMPORADA: Dictionary = {"year": 2026, "month": 7, "day": 4}


func before_each() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_SIN_TEMPORADA
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func test_la_granja_conecta_jugador_y_hud() -> void:
	var granja := ESCENA.instantiate() as Node2D
	add_child_autofree(granja)
	var jugador := granja.get_node("Jugador") as Jugador
	var etiqueta := granja.get_node("HUD/EtiquetaHerramienta") as Label
	assert_string_contains(etiqueta.text, "Azada")
	jugador.seleccionar_herramienta(2)
	assert_string_contains(etiqueta.text, "Regadera")


func test_la_granja_muestra_los_contadores_del_inventario_del_estado() -> void:
	var granja := ESCENA.instantiate() as Node2D
	add_child_autofree(granja)
	assert_eq((granja.get_node("HUD/%CantidadSemillas") as Label).text, "10")
	assert_eq((granja.get_node("HUD/%CantidadLulos") as Label).text, "0")


func test_cosechar_en_la_granja_sube_el_contador_y_llena_el_inventario_global() -> void:
	var granja := ESCENA.instantiate() as Node2D
	add_child_autofree(granja)
	var vista := granja.get_node("CampoCultivo").get_child(0) as ParcelaVista
	var lulo := EstadoJuego.CULTIVO_INICIAL
	vista.parcela.preparar()
	vista.parcela.sembrar(lulo)
	vista.parcela.planta.indice_etapa = lulo.etapas.size() - 1
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.position = vista.position + Vector2(-24, 0)
	jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)
	jugador.seleccionar_herramienta(3)
	assert_true(jugador.usar_herramienta())
	assert_eq(EstadoJuego.inventario.cantidad_de(lulo.item_cosecha), 3)
	assert_eq((granja.get_node("HUD/%CantidadLulos") as Label).text, "3")


func test_la_granja_abre_y_cierra_el_inventario_con_la_accion() -> void:
	var granja := ESCENA.instantiate() as Node2D
	add_child_autofree(granja)
	var ui := granja.get_node("CapaInventario/InventarioUi") as InventarioUi
	assert_false(ui.esta_abierto())
	for presionada: bool in [true, false]:
		var evento := InputEventAction.new()
		evento.action = "abrir_inventario"
		evento.pressed = presionada
		Input.parse_input_event(evento)
		await wait_process_frames(2)
	assert_true(ui.esta_abierto())
	ui.cerrar()
	assert_false(get_tree().paused)
