extends GutTest

const TOTAL: int = 10

var _busqueda: BusquedaVelitas


func before_each() -> void:
	_busqueda = BusquedaVelitas.new(TOTAL)


func _recoger(cantidad: int) -> void:
	for _vuelta in cantidad:
		_busqueda.recoger()


func test_empieza_sin_nada_encontrado_ni_entregado() -> void:
	assert_eq(_busqueda.total(), TOTAL)
	assert_eq(_busqueda.encontradas(), 0)
	assert_eq(_busqueda.en_mano(), 0)
	assert_eq(_busqueda.entregadas(), 0)
	assert_false(_busqueda.esta_completado())


func test_recoger_suma_a_encontradas_y_a_las_que_lleva() -> void:
	assert_true(_busqueda.recoger())
	_recoger(2)
	assert_eq(_busqueda.encontradas(), 3)
	assert_eq(_busqueda.en_mano(), 3)
	assert_eq(_busqueda.entregadas(), 0)


func test_no_se_pueden_recoger_mas_que_el_total() -> void:
	_recoger(TOTAL)
	assert_false(_busqueda.recoger())
	assert_eq(_busqueda.encontradas(), TOTAL)


func test_entregar_pasa_todas_las_que_lleva_y_devuelve_cuantas() -> void:
	_recoger(3)
	assert_eq(_busqueda.entregar(), 3)
	assert_eq(_busqueda.en_mano(), 0)
	assert_eq(_busqueda.entregadas(), 3)
	assert_eq(_busqueda.encontradas(), 3)


func test_entregar_sin_velitas_en_mano_no_hace_nada() -> void:
	assert_eq(_busqueda.entregar(), 0)
	assert_eq(_busqueda.entregadas(), 0)


func test_la_entrega_es_incremental() -> void:
	_recoger(2)
	_busqueda.entregar()
	_recoger(1)
	assert_eq(_busqueda.en_mano(), 1)
	assert_eq(_busqueda.entregar(), 1)
	assert_eq(_busqueda.entregadas(), 3)
	assert_false(_busqueda.esta_completado())


func test_se_completa_al_entregar_todas() -> void:
	_recoger(TOTAL)
	assert_false(_busqueda.esta_completado(), "encontrarlas no basta: hay que entregarlas")
	_busqueda.entregar()
	assert_true(_busqueda.esta_completado())


func test_faltan_por_encontrar_cuenta_las_que_siguen_escondidas() -> void:
	_recoger(4)
	assert_eq(_busqueda.faltan_por_encontrar(), TOTAL - 4)


func test_el_texto_del_contador_cuenta_las_entregadas() -> void:
	_recoger(5)
	assert_eq(_busqueda.texto_contador(), "0 / 10")
	_busqueda.entregar()
	assert_eq(_busqueda.texto_contador(), "5 / 10")


func test_un_total_cero_nunca_se_completa() -> void:
	var vacia := BusquedaVelitas.new(0)
	assert_false(vacia.esta_completado())
	assert_false(vacia.recoger())
