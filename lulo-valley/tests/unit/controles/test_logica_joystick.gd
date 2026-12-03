extends GutTest

const RADIO: float = 60.0
const ZONA_MUERTA: float = 0.2

var _logica: LogicaJoystick


func before_each() -> void:
	_logica = LogicaJoystick.new(RADIO, ZONA_MUERTA)


func test_dentro_de_la_zona_muerta_no_hay_movimiento() -> void:
	assert_eq(_logica.vector(Vector2(RADIO * 0.1, 0.0)), Vector2.ZERO)


func test_sin_desplazamiento_no_hay_movimiento() -> void:
	assert_eq(_logica.vector(Vector2.ZERO), Vector2.ZERO)


func test_en_el_borde_la_fuerza_es_uno() -> void:
	assert_almost_eq(_logica.vector(Vector2(RADIO, 0.0)), Vector2.RIGHT, Vector2(0.001, 0.001))


func test_mas_alla_del_radio_se_limita_a_uno() -> void:
	var resultado: Vector2 = _logica.vector(Vector2(0.0, -RADIO * 3.0))
	assert_almost_eq(resultado.length(), 1.0, 0.001)
	assert_almost_eq(resultado.y, -1.0, 0.001)


func test_la_fuerza_crece_de_forma_analogica() -> void:
	var poca: float = _logica.vector(Vector2(RADIO * 0.4, 0.0)).length()
	var mucha: float = _logica.vector(Vector2(RADIO * 0.8, 0.0)).length()
	assert_gt(poca, 0.0)
	assert_gt(mucha, poca)
	assert_lt(mucha, 1.0)


func test_justo_al_salir_de_la_zona_muerta_la_fuerza_es_casi_cero() -> void:
	var resultado: Vector2 = _logica.vector(Vector2(RADIO * (ZONA_MUERTA + 0.01), 0.0))
	assert_lt(resultado.length(), 0.05)


func test_fuerzas_hacia_la_derecha() -> void:
	var fuerzas: Dictionary = _logica.fuerzas(Vector2.RIGHT)
	assert_eq(fuerzas[&"mover_derecha"] as float, 1.0)
	assert_eq(fuerzas[&"mover_izquierda"] as float, 0.0)
	assert_eq(fuerzas[&"mover_arriba"] as float, 0.0)
	assert_eq(fuerzas[&"mover_abajo"] as float, 0.0)


func test_fuerzas_hacia_arriba_a_la_izquierda() -> void:
	var fuerzas: Dictionary = _logica.fuerzas(Vector2(-0.5, -0.25))
	assert_eq(fuerzas[&"mover_izquierda"] as float, 0.5)
	assert_eq(fuerzas[&"mover_arriba"] as float, 0.25)
	assert_eq(fuerzas[&"mover_derecha"] as float, 0.0)
	assert_eq(fuerzas[&"mover_abajo"] as float, 0.0)


func test_fuerzas_hacia_abajo() -> void:
	var fuerzas: Dictionary = _logica.fuerzas(Vector2.DOWN)
	assert_eq(fuerzas[&"mover_abajo"] as float, 1.0)
	assert_eq(fuerzas[&"mover_arriba"] as float, 0.0)
