extends GutTest
## Ruta de varios tramos rectos: longitud, posición y dirección según la distancia recorrida.

var _ruta: RutaCaminata


func before_each() -> void:
	_ruta = RutaCaminata.new(PackedVector2Array([Vector2(0, 0), Vector2(100, 0), Vector2(100, 50)]))


func test_la_longitud_suma_los_tramos() -> void:
	assert_eq(_ruta.longitud(), 150.0)


func test_en_distancia_cero_esta_en_el_primer_punto() -> void:
	assert_eq(_ruta.posicion_en(0.0), Vector2(0, 0))


func test_a_mitad_de_un_tramo_interpola() -> void:
	assert_eq(_ruta.posicion_en(50.0), Vector2(50, 0))


func test_pasado_un_vertice_sigue_por_el_tramo_siguiente() -> void:
	assert_eq(_ruta.posicion_en(120.0), Vector2(100, 20))


func test_una_distancia_negativa_se_queda_al_inicio() -> void:
	assert_eq(_ruta.posicion_en(-30.0), Vector2(0, 0))


func test_una_distancia_mayor_que_la_ruta_se_queda_al_final() -> void:
	assert_eq(_ruta.posicion_en(999.0), Vector2(100, 50))


func test_la_direccion_es_la_del_tramo_actual() -> void:
	assert_eq(_ruta.direccion_en(10.0), Vector2.RIGHT)
	assert_eq(_ruta.direccion_en(120.0), Vector2.DOWN)


func test_la_direccion_al_final_es_la_del_ultimo_tramo() -> void:
	assert_eq(_ruta.direccion_en(999.0), Vector2.DOWN)


func test_una_ruta_con_menos_de_dos_puntos_no_es_valida() -> void:
	var vacia := RutaCaminata.new(PackedVector2Array())
	var uno := RutaCaminata.new(PackedVector2Array([Vector2(3, 4)]))
	assert_false(vacia.es_valida())
	assert_false(uno.es_valida())
	assert_true(_ruta.es_valida())
	assert_eq(vacia.longitud(), 0.0)
	assert_eq(vacia.posicion_en(5.0), Vector2.ZERO)
	assert_eq(uno.posicion_en(5.0), Vector2(3, 4))
	assert_eq(uno.direccion_en(5.0), Vector2.ZERO)


func test_los_puntos_repetidos_no_rompen_la_direccion() -> void:
	var ruta := RutaCaminata.new(PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2(0, 10)]))
	assert_eq(ruta.longitud(), 10.0)
	assert_eq(ruta.direccion_en(5.0), Vector2.DOWN)
	assert_eq(ruta.posicion_en(5.0), Vector2(0, 5))
