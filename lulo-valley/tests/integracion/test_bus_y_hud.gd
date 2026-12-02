extends GutTest

const ESCENA_HUD: PackedScene = preload("res://scenes/ui/hud.tscn")


func test_bus_eventos_declara_dia_cambiado() -> void:
	assert_true(BusEventos.has_signal("dia_cambiado"))


func test_las_acciones_de_entrada_existen() -> void:
	for accion: String in ["herramienta_1", "herramienta_2", "herramienta_3", "herramienta_4"]:
		assert_true(InputMap.has_action(accion), accion)


func test_el_atajo_temporal_f2_ya_no_existe() -> void:
	assert_false(InputMap.has_action("debug_avanzar_dia"))
	assert_false(
		FileAccess.file_exists("res://scripts/presentacion/depuracion/atajos_depuracion.gd")
	)


func test_hud_muestra_la_herramienta_activa() -> void:
	var hud := ESCENA_HUD.instantiate() as Hud
	add_child_autofree(hud)
	hud.mostrar_herramienta(Regadera.new())
	var etiqueta := hud.get_node("EtiquetaHerramienta") as Label
	assert_string_contains(etiqueta.text, "Regadera")


func test_hud_muestra_solo_la_herramienta_sin_instrucciones_de_teclas() -> void:
	var hud := ESCENA_HUD.instantiate() as Hud
	add_child_autofree(hud)
	hud.mostrar_herramienta(Regadera.new())
	var etiqueta := hud.get_node("EtiquetaHerramienta") as Label
	assert_eq(etiqueta.text, "Herramienta: Regadera")


func test_hud_muestra_el_icono_de_la_herramienta_activa() -> void:
	var hud := ESCENA_HUD.instantiate() as Hud
	add_child_autofree(hud)
	hud.mostrar_herramienta(Canasta.new(Inventario.new()))
	var icono := hud.get_node("%IconoHerramienta") as TextureRect
	assert_not_null(icono.texture)
	assert_eq(icono.texture, Canasta.new(Inventario.new()).icono)


func test_hud_muestra_los_contadores_de_semillas_y_lulos() -> void:
	var lulo := load("res://datos/cultivos/lulo.tres") as DatosCultivo
	var inventario := InventarioDePrueba.con_semillas()
	var hud := ESCENA_HUD.instantiate() as Hud
	add_child_autofree(hud)
	hud.configurar_contadores(inventario, lulo.item_semilla, lulo.item_cosecha)
	assert_eq((hud.get_node("%CantidadSemillas") as Label).text, "10")
	assert_eq((hud.get_node("%CantidadLulos") as Label).text, "0")
	inventario.agregar(lulo.item_cosecha, 3)
	inventario.quitar(lulo.item_semilla, 1)
	assert_eq((hud.get_node("%CantidadSemillas") as Label).text, "9")
	assert_eq((hud.get_node("%CantidadLulos") as Label).text, "3")
