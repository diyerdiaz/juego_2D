extends GutTest

const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")

var _jugador: Jugador
var _otro: Node2D


func before_each() -> void:
	_jugador = ESCENA_JUGADOR.instantiate() as Jugador
	add_child_autofree(_jugador)
	_otro = Node2D.new()
	add_child_autofree(_otro)
	await wait_physics_frames(2)


func test_entregar_el_control_lo_quita_y_oculta_al_jugador() -> void:
	_jugador.entregar_control(_otro)
	await wait_physics_frames(1)
	assert_true(_jugador.esta_entregado())
	assert_false(_jugador.control_manual)
	assert_false(_jugador.visible)
	var cuerpo := _jugador.get_node("CollisionShape2D") as CollisionShape2D
	assert_true(cuerpo.disabled)


func test_entregado_no_usa_herramientas_ni_interactua() -> void:
	_jugador.entregar_control(_otro)
	assert_false(_jugador.usar_herramienta())
	assert_false(_jugador.interactuar())


func test_entregado_no_se_mueve_por_su_cuenta() -> void:
	_jugador.entregar_control(_otro)
	_jugador.entrada_externa = Vector2.RIGHT
	var antes: Vector2 = _jugador.position
	await wait_physics_frames(3)
	assert_eq(_jugador.position, antes)


func test_recuperar_el_control_lo_devuelve_en_la_posicion_indicada() -> void:
	_jugador.entregar_control(_otro)
	_jugador.recuperar_control(Vector2(40, 8))
	await wait_physics_frames(1)
	assert_false(_jugador.esta_entregado())
	assert_true(_jugador.control_manual)
	assert_true(_jugador.visible)
	assert_eq(_jugador.global_position, Vector2(40, 8))
	var cuerpo := _jugador.get_node("CollisionShape2D") as CollisionShape2D
	assert_false(cuerpo.disabled)


func test_recuperar_restaura_el_modo_de_control_previo() -> void:
	_jugador.control_manual = false
	_jugador.entregar_control(_otro)
	_jugador.recuperar_control(Vector2.ZERO)
	assert_false(_jugador.control_manual)


func test_recuperar_sin_haber_entregado_no_hace_nada() -> void:
	_jugador.global_position = Vector2(5, 5)
	_jugador.recuperar_control(Vector2(99, 99))
	assert_eq(_jugador.global_position, Vector2(5, 5))


func test_recuperar_el_control_emite_la_senal() -> void:
	watch_signals(_jugador)
	_jugador.entregar_control(_otro)
	assert_signal_not_emitted(_jugador, "control_recuperado")
	_jugador.recuperar_control(Vector2.ZERO)
	assert_signal_emitted(_jugador, "control_recuperado")
