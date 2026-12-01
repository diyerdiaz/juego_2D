extends GutTest

const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")
const ESCENA_PARCELA: PackedScene = preload("res://scenes/agricultura/parcela.tscn")

var _jugador: Jugador
var _sprite: AnimatedSprite2D


func before_each() -> void:
	_jugador = ESCENA_JUGADOR.instantiate() as Jugador
	_jugador.control_manual = false
	add_child_autofree(_jugador)
	_sprite = _jugador.get_node("AnimatedSprite2D") as AnimatedSprite2D
	await wait_physics_frames(2)


func test_nombre_de_animacion_segun_estado_y_direccion() -> void:
	assert_eq(AnimadorJugador.nombre_animacion(&"caminar", Vector2.UP), &"caminar_arriba")
	assert_eq(AnimadorJugador.nombre_animacion(&"quieto", Vector2.DOWN), &"quieto_abajo")
	assert_eq(AnimadorJugador.nombre_animacion(&"usar", Vector2.LEFT), &"usar_izquierda")
	assert_eq(AnimadorJugador.nombre_animacion(&"usar", Vector2.RIGHT), &"usar_derecha")


func test_empieza_quieto_mirando_abajo() -> void:
	assert_eq(_sprite.animation, &"quieto_abajo")
	assert_true(_sprite.is_playing())


func test_moverse_reproduce_caminar_en_cada_direccion() -> void:
	var casos: Dictionary = {
		Vector2.RIGHT: &"caminar_derecha",
		Vector2.LEFT: &"caminar_izquierda",
		Vector2.UP: &"caminar_arriba",
		Vector2.DOWN: &"caminar_abajo",
	}
	for direccion: Vector2 in casos:
		_jugador.entrada_externa = direccion
		await wait_physics_frames(3)
		assert_eq(_sprite.animation, casos[direccion] as StringName)


func test_al_detenerse_vuelve_a_quieto_en_la_misma_direccion() -> void:
	_jugador.entrada_externa = Vector2.LEFT
	await wait_physics_frames(3)
	_jugador.entrada_externa = Vector2.ZERO
	await wait_physics_frames(3)
	assert_eq(_sprite.animation, &"quieto_izquierda")


func test_herramienta_usada_reproduce_usar_y_bloquea_el_movimiento() -> void:
	_jugador.mirar_hacia(Vector2.UP)
	_jugador.herramienta_usada.emit(_jugador.direccion_mirada)
	assert_eq(_sprite.animation, &"usar_arriba")
	assert_true(_jugador.movimiento_bloqueado)
	_jugador.entrada_externa = Vector2.RIGHT
	var antes: Vector2 = _jugador.position
	await wait_physics_frames(2)
	assert_eq(_jugador.position, antes)


func test_al_terminar_usar_vuelve_a_quieto_y_libera_el_movimiento() -> void:
	_jugador.mirar_hacia(Vector2.RIGHT)
	_jugador.herramienta_usada.emit(_jugador.direccion_mirada)
	await wait_for_signal(_sprite.animation_finished, 2.0)
	await wait_physics_frames(2)
	assert_eq(_sprite.animation, &"quieto_derecha")
	assert_false(_jugador.movimiento_bloqueado)


func test_al_terminar_usar_con_entrada_vuelve_a_caminar() -> void:
	_jugador.herramienta_usada.emit(_jugador.direccion_mirada)
	_jugador.entrada_externa = Vector2.DOWN
	await wait_for_signal(_sprite.animation_finished, 2.0)
	await wait_physics_frames(3)
	assert_eq(_sprite.animation, &"caminar_abajo")


func test_usar_una_herramienta_sobre_una_parcela_emite_la_senal() -> void:
	var vista := ESCENA_PARCELA.instantiate() as ParcelaVista
	vista.position = Vector2(0, 24)
	add_child_autofree(vista)
	_jugador.configurar_selector(
		FabricaSelectorHerramientas.crear(InventarioDePrueba.con_semillas())
	)
	await wait_physics_frames(3)
	watch_signals(_jugador)
	assert_true(_jugador.usar_herramienta())
	assert_signal_emitted(_jugador, "herramienta_usada")
	assert_eq(_sprite.animation, &"usar_abajo")


func test_sin_animacion_de_usar_no_se_bloquea_el_movimiento() -> void:
	var frames := _sprite.sprite_frames.duplicate() as SpriteFrames
	frames.remove_animation(&"usar_abajo")
	_sprite.sprite_frames = frames
	_jugador.herramienta_usada.emit(Vector2.DOWN)
	assert_false(_jugador.movimiento_bloqueado)


func test_mientras_esta_bloqueado_no_se_puede_repetir_la_accion() -> void:
	var vista := ESCENA_PARCELA.instantiate() as ParcelaVista
	vista.position = Vector2(0, 24)
	add_child_autofree(vista)
	_jugador.configurar_selector(
		FabricaSelectorHerramientas.crear(InventarioDePrueba.con_semillas())
	)
	await wait_physics_frames(3)
	assert_true(_jugador.usar_herramienta())
	assert_true(_jugador.movimiento_bloqueado)
	assert_false(_jugador.usar_herramienta())
	assert_false(_jugador.interactuar())


func test_dos_usos_seguidos_terminan_liberando_el_movimiento() -> void:
	_jugador.herramienta_usada.emit(Vector2.DOWN)
	_jugador.herramienta_usada.emit(Vector2.DOWN)
	assert_true(_jugador.movimiento_bloqueado)
	await wait_until(func() -> bool: return not _jugador.movimiento_bloqueado, 2.0)
	await wait_physics_frames(2)
	assert_false(_jugador.movimiento_bloqueado)
	assert_eq(_sprite.animation, &"quieto_abajo")


func test_sin_objetivo_no_se_emite_herramienta_usada() -> void:
	watch_signals(_jugador)
	_jugador.usar_herramienta()
	assert_signal_not_emitted(_jugador, "herramienta_usada")
