extends GutTest

const ESCENA_CAMA: PackedScene = preload("res://scenes/objetos/cama.tscn")
const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")

var _cama: Cama


func before_each() -> void:
	_cama = ESCENA_CAMA.instantiate() as Cama
	_cama.position = Vector2(48, 16)
	add_child_autofree(_cama)


func test_la_cama_es_un_interactuable_en_la_capa_3() -> void:
	assert_true(_cama.get_collision_layer_value(3))
	assert_true(_cama.is_in_group("interactuables"))
	assert_true(_cama.has_method("interactuar"))
	assert_not_null(_cama.get_node("CollisionShape2D") as CollisionShape2D)


func test_la_cama_muestra_su_sprite() -> void:
	var sprite := _cama.get_node("Sprite2D") as Sprite2D
	assert_not_null(sprite.texture)
	assert_eq(sprite.texture.get_size(), Vector2(32, 64))


func test_interactuar_pide_dormir_por_el_bus() -> void:
	watch_signals(BusEventos)
	assert_true(_cama.interactuar())
	assert_signal_emit_count(BusEventos, "dormir_solicitado", 1)


func test_el_jugador_frente_a_la_cama_duerme_con_interactuar() -> void:
	var jugador := ESCENA_JUGADOR.instantiate() as Jugador
	jugador.position = Vector2(16, 16)
	add_child_autofree(jugador)
	jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)
	watch_signals(BusEventos)
	assert_true(jugador.interactuar())
	assert_signal_emit_count(BusEventos, "dormir_solicitado", 1)


func test_la_accion_interactuar_hace_dormir_al_jugador() -> void:
	var jugador := ESCENA_JUGADOR.instantiate() as Jugador
	jugador.position = Vector2(16, 16)
	add_child_autofree(jugador)
	jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)
	watch_signals(BusEventos)
	var evento := InputEventAction.new()
	evento.action = "interactuar"
	evento.pressed = true
	Input.parse_input_event(evento)
	await wait_process_frames(2)
	assert_signal_emit_count(BusEventos, "dormir_solicitado", 1)
	Input.action_release("interactuar")


func test_sin_nada_enfrente_interactuar_no_hace_nada() -> void:
	var jugador := ESCENA_JUGADOR.instantiate() as Jugador
	jugador.position = Vector2(-300, -300)
	add_child_autofree(jugador)
	await wait_physics_frames(3)
	watch_signals(BusEventos)
	assert_false(jugador.interactuar())
	assert_signal_not_emitted(BusEventos, "dormir_solicitado")


func test_una_parcela_no_se_confunde_con_un_interactuable() -> void:
	var escena := load("res://scenes/agricultura/parcela.tscn") as PackedScene
	var parcela := escena.instantiate() as Node2D
	parcela.position = Vector2(-300, -300)
	add_child_autofree(parcela)
	var jugador := ESCENA_JUGADOR.instantiate() as Jugador
	jugador.position = Vector2(-324, -300)
	add_child_autofree(jugador)
	jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)
	assert_false(jugador.interactuar())
