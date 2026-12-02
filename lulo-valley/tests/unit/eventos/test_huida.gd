extends GutTest

const ZONA: Rect2 = Rect2(0, 0, 400, 200)
const MARGEN: float = 12.0
const CENTRO: Vector2 = Vector2(200, 100)


func test_se_aleja_de_la_amenaza() -> void:
	var direccion: Vector2 = Huida.direccion(Vector2(100, 100), Vector2(80, 100), ZONA, MARGEN, 0.0)
	assert_gt(direccion.x, 0.99)
	assert_almost_eq(direccion.length(), 1.0, 0.001)


func test_el_desvio_gira_la_huida_para_esquivar() -> void:
	var recta: Vector2 = Huida.direccion(Vector2(100, 100), Vector2(80, 100), ZONA, MARGEN, 0.0)
	var desviada: Vector2 = Huida.direccion(Vector2(100, 100), Vector2(80, 100), ZONA, MARGEN, 0.6)
	assert_gt(absf(desviada.y), 0.4)
	assert_gt(desviada.x, 0.0)
	assert_ne(recta, desviada)


func test_con_la_amenaza_encima_no_da_valores_invalidos() -> void:
	var direccion: Vector2 = Huida.direccion(
		Vector2(100, 100), Vector2(100, 100), ZONA, MARGEN, 0.0
	)
	assert_almost_eq(direccion.length(), 1.0, 0.001)


func test_junto_a_una_pared_desliza_en_vez_de_chocar() -> void:
	var junto_a_la_pared := Vector2(ZONA.end.x - 2.0, 100)
	var direccion: Vector2 = Huida.direccion(junto_a_la_pared, Vector2(380, 80), ZONA, MARGEN, 0.0)
	assert_eq(direccion.x, 0.0)
	assert_gt(direccion.y, 0.9)


func test_acorralado_contra_la_pared_corre_hacia_el_centro() -> void:
	var junto_a_la_pared := Vector2(ZONA.end.x - 2.0, 100)
	var direccion: Vector2 = Huida.direccion(junto_a_la_pared, Vector2(300, 100), ZONA, MARGEN, 0.0)
	assert_lt(direccion.x, -0.9)


func test_en_una_esquina_se_dirige_al_centro() -> void:
	var esquina := Vector2(2, 2)
	var direccion: Vector2 = Huida.direccion(esquina, Vector2(60, 60), ZONA, MARGEN, 0.0)
	var hacia_el_centro: Vector2 = (CENTRO - esquina).normalized()
	assert_almost_eq(direccion.dot(hacia_el_centro), 1.0, 0.001)


func test_limitar_deja_los_puntos_dentro_de_la_zona() -> void:
	assert_eq(Huida.limitar(Vector2(-50, 300), ZONA), Vector2(0, 200))
	assert_eq(Huida.limitar(Vector2(120, 80), ZONA), Vector2(120, 80))


func test_punto_aleatorio_cae_dentro_de_la_zona() -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = 5
	for _vuelta in 50:
		assert_true(ZONA.has_point(Huida.punto_en(ZONA, MARGEN, azar)))
