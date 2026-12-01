extends GutTest

const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")


func before_each() -> void:
	EstadoJuego.nueva_partida()


func test_la_partida_nueva_empieza_con_10_semillas_de_lulo() -> void:
	assert_eq(EstadoJuego.inventario.cantidad_de(LULO.item_semilla), 10)
	assert_eq(EstadoJuego.inventario.cantidad_de(LULO.item_cosecha), 0)


func test_nueva_partida_reinicia_el_inventario() -> void:
	var anterior: Inventario = EstadoJuego.inventario
	EstadoJuego.inventario.agregar(LULO.item_cosecha, 5)
	EstadoJuego.nueva_partida()
	assert_ne(EstadoJuego.inventario, anterior)
	assert_eq(EstadoJuego.inventario.cantidad_de(LULO.item_cosecha), 0)
	assert_eq(EstadoJuego.inventario.cantidad_de(LULO.item_semilla), 10)


func test_el_inventario_tiene_12_espacios() -> void:
	assert_eq(EstadoJuego.inventario.cantidad_espacios(), 12)


func test_estado_juego_esta_registrado_como_autoload_despues_del_bus() -> void:
	var autoloads: Array[String] = []
	for propiedad in ProjectSettings.get_property_list():
		var nombre: String = propiedad["name"]
		if nombre.begins_with("autoload/"):
			autoloads.append(nombre.trim_prefix("autoload/"))
	assert_true(autoloads.has("EstadoJuego"))
	assert_gt(autoloads.find("EstadoJuego"), autoloads.find("BusEventos"))


func test_la_partida_nueva_empieza_con_5_abonos() -> void:
	var abono := load("res://datos/items/abono.tres") as DatosItem
	assert_eq(EstadoJuego.inventario.cantidad_de(abono), 5)
