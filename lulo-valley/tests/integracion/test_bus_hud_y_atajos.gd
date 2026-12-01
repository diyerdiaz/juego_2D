extends GutTest

const ESCENA_HUD: PackedScene = preload("res://scenes/ui/hud.tscn")
const ATAJOS: GDScript = preload("res://scripts/presentacion/depuracion/atajos_depuracion.gd")


func test_bus_eventos_declara_dia_cambiado() -> void:
	assert_true(BusEventos.has_signal("dia_cambiado"))


func test_las_acciones_de_entrada_existen() -> void:
	for accion: String in ["herramienta_1", "herramienta_2", "herramienta_3", "debug_avanzar_dia"]:
		assert_true(InputMap.has_action(accion), accion)


func test_hud_muestra_la_herramienta_activa() -> void:
	var hud := ESCENA_HUD.instantiate() as Hud
	add_child_autofree(hud)
	hud.mostrar_herramienta(Regadera.new())
	var etiqueta := hud.get_node("EtiquetaHerramienta") as Label
	assert_string_contains(etiqueta.text, "Regadera")


func test_f2_emite_dia_cambiado_en_debug() -> void:
	var atajos := ATAJOS.new() as Node
	add_child_autofree(atajos)
	watch_signals(BusEventos)
	var evento := InputEventAction.new()
	evento.action = "debug_avanzar_dia"
	evento.pressed = true
	Input.parse_input_event(evento)
	await wait_process_frames(2)
	assert_signal_emitted(BusEventos, "dia_cambiado")
