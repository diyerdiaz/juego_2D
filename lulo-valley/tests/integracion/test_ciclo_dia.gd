extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/ciclo_dia.tscn")
const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const DATOS: DatosCicloDia = preload("res://datos/mundo/ciclo_dia.tres")

var _ciclo: CicloDia


func before_each() -> void:
	EstadoJuego.nueva_partida()
	_ciclo = ESCENA.instantiate() as CicloDia
	add_child_autofree(_ciclo)


func after_each() -> void:
	EstadoJuego.nueva_partida()


func _modulador() -> CanvasModulate:
	return _ciclo.get_node("CanvasModulate") as CanvasModulate


func test_el_color_sigue_la_hora_del_calendario() -> void:
	EstadoJuego.calendario.adelantar_a(12 * 60)
	_ciclo.actualizar()
	assert_eq(_modulador().color, DATOS.color_en(12 * 60))
	EstadoJuego.calendario.adelantar_a(22 * 60)
	_ciclo.actualizar()
	assert_eq(_modulador().color, DATOS.color_en(22 * 60))


func test_al_pasar_el_tiempo_el_color_se_actualiza_solo() -> void:
	EstadoJuego.calendario.adelantar_a(22 * 60)
	_ciclo._process(0.016)
	assert_eq(_modulador().color, DATOS.color_en(22 * 60))


func test_dentro_de_la_casa_la_luz_es_la_de_interior_aunque_sea_de_noche() -> void:
	EstadoJuego.calendario.adelantar_a(22 * 60)
	_ciclo.poner_en_interior(true)
	assert_eq(_modulador().color, DATOS.color_interior)
	_ciclo.poner_en_interior(false)
	assert_eq(_modulador().color, DATOS.color_en(22 * 60))


func test_la_granja_tiene_ciclo_dia_noche_conectado_a_los_limites() -> void:
	var granja: Node2D = GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	var ciclo: CicloDia = granja.get_node("CicloDia") as CicloDia
	var modulador: CanvasModulate = ciclo.get_node("CanvasModulate") as CanvasModulate
	EstadoJuego.calendario.adelantar_a(22 * 60)
	ciclo.actualizar()
	assert_eq(modulador.color, DATOS.color_en(22 * 60))
	(granja.get_node("Jugador") as Jugador).global_position = Vector2(2000, 0)
	(granja.get_node("LimitesCamara") as LimitesCamara)._process(0.0)
	assert_eq(modulador.color, DATOS.color_interior, "dentro de la casa se ve con luz de interior")


func test_de_noche_brillan_las_luces_del_pesebre_el_arbol_y_la_casa() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var granja: Node2D = GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	EstadoJuego.calendario.adelantar_a(22 * 60)
	var luces: Array[Node] = granja.find_children("*", "PointLight2D", true, false)
	var duenos: Array[String] = []
	for nodo: Node in luces:
		var luz := nodo as PointLight2D
		assert_gt(luz.energy, 0.0)
		assert_not_null(luz.texture)
		duenos.append(luz.get_parent().name)
	assert_has(duenos, "Pesebre")
	assert_has(duenos, "Copa")
	assert_has(duenos, "CasaNavidad")
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func test_el_hud_y_el_inventario_van_en_capas_aparte_y_no_se_oscurecen() -> void:
	var granja: Node2D = GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	assert_true(granja.get_node("HUD") is CanvasLayer)
	assert_true(granja.get_node("CapaInventario") is CanvasLayer)
	assert_true(granja.get_node("TransicionDormir") is CanvasLayer)
