extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/trineo_papa_noel.tscn")
const ORIGEN: Vector2 = Vector2(-300, -200)
const ATERRIZAJE: Vector2 = Vector2(100, 60)
const SALIDA: Vector2 = Vector2(400, -240)
const DURACION: float = 0.4

var _trineo: TrineoPapaNoel


func before_each() -> void:
	_trineo = ESCENA.instantiate() as TrineoPapaNoel
	_trineo.position = ORIGEN
	add_child_autofree(_trineo)


func test_tiene_trineo_con_renos_y_punto_de_globo() -> void:
	var sprite := _trineo.get_node("Sprite2D") as Sprite2D
	assert_not_null(sprite.texture)
	assert_not_null(_trineo.get_node("PuntoGlobo") as Marker2D)


func test_aterrizar_llega_al_destino_y_avisa() -> void:
	watch_signals(_trineo)
	_trineo.aterrizar(ATERRIZAJE, DURACION)
	await wait_for_signal(_trineo.aterrizado, 3.0)
	assert_signal_emitted(_trineo, "aterrizado")
	assert_eq(_trineo.position, ATERRIZAJE)
	assert_true(_trineo.esta_en_tierra())


func test_despegar_se_va_al_destino_y_avisa() -> void:
	_trineo.position = ATERRIZAJE
	watch_signals(_trineo)
	_trineo.despegar(SALIDA, DURACION)
	await wait_for_signal(_trineo.se_fue, 3.0)
	assert_signal_emitted(_trineo, "se_fue")
	assert_eq(_trineo.position, SALIDA)
	assert_false(_trineo.esta_en_tierra())


func test_papa_noel_dice_su_frase_en_un_globo() -> void:
	var globo: GloboDialogo = _trineo.decir("¡Jo, jo, jo!", 2.0)
	assert_not_null(globo)
	assert_eq(globo.texto(), "¡Jo, jo, jo!")
	assert_eq(_trineo.globo_actual(), globo)


func test_acelerar_hace_el_vuelo_mas_corto() -> void:
	_trineo.acelerar(4.0)
	var inicio: int = Time.get_ticks_msec()
	_trineo.aterrizar(ATERRIZAJE, 2.0)
	await wait_for_signal(_trineo.aterrizado, 3.0)
	assert_lt(Time.get_ticks_msec() - inicio, 1500)


func _sprite() -> Sprite2D:
	return _trineo.get_node("Sprite2D") as Sprite2D


func _punto_globo() -> Marker2D:
	return _trineo.get_node("PuntoGlobo") as Marker2D


func test_vuela_hacia_la_derecha_con_los_renos_delante() -> void:
	_trineo.aterrizar(ATERRIZAJE, DURACION)
	assert_true(_trineo.mira_a_la_derecha())
	assert_true(_sprite().flip_h)


func test_vuela_hacia_la_izquierda_con_los_renos_delante() -> void:
	_trineo.position = ATERRIZAJE
	_trineo.despegar(Vector2(-400, -240), DURACION)
	assert_false(_trineo.mira_a_la_derecha())
	assert_false(_sprite().flip_h)


func test_al_despegar_hacia_la_derecha_sigue_mirando_a_la_derecha() -> void:
	_trineo.aterrizar(ATERRIZAJE, DURACION)
	await wait_for_signal(_trineo.aterrizado, 3.0)
	_trineo.despegar(SALIDA, DURACION)
	assert_true(_sprite().flip_h)


func test_el_globo_queda_del_lado_de_papa_noel_al_voltear_el_sprite() -> void:
	var antes: float = _punto_globo().position.x
	_trineo.aterrizar(ATERRIZAJE, DURACION)
	assert_eq(_punto_globo().position.x, -antes)
	var globo: GloboDialogo = _trineo.decir("Hola", 1.0)
	assert_eq(globo.position, _punto_globo().position)


func test_el_destino_en_la_misma_x_conserva_la_orientacion() -> void:
	_trineo.aterrizar(ATERRIZAJE, DURACION)
	_trineo.despegar(Vector2(ATERRIZAJE.x, -300), DURACION)
	assert_true(_sprite().flip_h)


func test_el_punto_del_globo_esta_sobre_la_cabeza_de_papa_noel() -> void:
	assert_almost_eq(absf(_punto_globo().position.x), 16.0, 0.5)


func test_el_globo_ya_creado_cambia_de_lado_al_voltear_el_trineo() -> void:
	_trineo.position = ATERRIZAJE
	var globo: GloboDialogo = _trineo.decir("Hola", 5.0)
	var antes: float = globo.position.x
	_trineo.despegar(SALIDA, DURACION)
	assert_eq(globo.position.x, -antes)
