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
