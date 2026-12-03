extends GutTest

const ESCENA: PackedScene = preload("res://scenes/efectos/fuegos_artificiales.tscn")
const DATOS_BASE: DatosFuegos = preload("res://datos/fuegos/fuegos_estandar.tres")
const ALBORADA: PackedScene = preload("res://scenes/eventos/alborada_diciembre.tscn")

var _fuegos: FuegosArtificiales


func before_each() -> void:
	_fuegos = ESCENA.instantiate() as FuegosArtificiales
	_fuegos.datos = DATOS_BASE.duplicate() as DatosFuegos
	add_child_autofree(_fuegos)


func _lanzador(posicion: Vector2) -> Node2D:
	var nodo := Node2D.new()
	add_child_autofree(nodo)
	nodo.global_position = posicion
	return nodo


func test_el_cohete_sale_de_la_posicion_del_lanzador() -> void:
	_fuegos.lanzadores = [_lanzador(Vector2(120, 40))]
	var cohete: Node2D = _fuegos.lanzar_cohete()
	assert_eq(cohete.position, Vector2(120, 40))


func test_los_lanzadores_se_turnan_los_cohetes() -> void:
	var a: Node2D = _lanzador(Vector2(10, 0))
	var b: Node2D = _lanzador(Vector2(50, 0))
	_fuegos.lanzadores = [a, b]
	assert_eq(_fuegos.lanzar_cohete().position, a.global_position)
	assert_eq(_fuegos.lanzar_cohete().position, b.global_position)
	assert_eq(_fuegos.lanzar_cohete().position, a.global_position)


func test_avisa_que_lanzador_tiro_el_cohete() -> void:
	var a: Node2D = _lanzador(Vector2(10, 0))
	_fuegos.lanzadores = [a]
	watch_signals(_fuegos)
	_fuegos.lanzar_cohete()
	assert_signal_emitted_with_parameters(_fuegos, "cohete_lanzado_por", [a])


func test_el_cohete_lanzado_por_un_lanzador_sube_y_explota() -> void:
	_fuegos.datos.duracion_vuelo = 0.1
	_fuegos.lanzadores = [_lanzador(Vector2(0, 0))]
	_fuegos.lanzar_cohete()
	await wait_seconds(0.3)
	assert_eq(_fuegos.explosiones, 1)


func test_sin_lanzadores_sale_desde_abajo_como_antes() -> void:
	var cohete: Node2D = _fuegos.lanzar_cohete()
	var suelo: float = get_viewport().get_visible_rect().end.y
	assert_almost_eq(cohete.position.y, suelo, 1.0)
	assert_eq(_fuegos.cohetes_lanzados, 1)


func test_la_alborada_hace_que_sus_elfos_lancen_la_polvora() -> void:
	var alborada := ALBORADA.instantiate() as AlboradaDiciembre
	alborada.fecha = {"year": 2026, "month": 12, "day": 1}
	add_child_autofree(alborada)
	alborada.iniciar()
	var fuegos := alborada.get_node("Fuegos") as FuegosArtificiales
	assert_eq(fuegos.lanzadores.size(), alborada.elfos.size())
	var cohete: Node2D = fuegos.lanzar_cohete()
	var salio_de_un_elfo: bool = alborada.elfos.any(
		func(elfo: Elfo) -> bool: return elfo.global_position == cohete.position
	)
	assert_true(salio_de_un_elfo)
