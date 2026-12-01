extends GutTest

const ESCENA_CABALLO: PackedScene = preload("res://scenes/entidades/caballo.tscn")
const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")
const ESCENA_PARCELA: PackedScene = preload("res://scenes/agricultura/parcela.tscn")

var _caballo: Caballo
var _jugador: Jugador
var _sprite: AnimatedSprite2D


func before_each() -> void:
	_caballo = ESCENA_CABALLO.instantiate() as Caballo
	_caballo.vagar = false
	_caballo.control_manual = false
	add_child_autofree(_caballo)
	_jugador = ESCENA_JUGADOR.instantiate() as Jugador
	_jugador.position = Vector2(-40, 0)
	add_child_autofree(_jugador)
	_sprite = _caballo.get_node("AnimatedSprite2D") as AnimatedSprite2D
	await wait_physics_frames(3)


func _montar() -> void:
	assert_true(_caballo.montar(_jugador))
	await wait_physics_frames(2)


func test_configuracion_de_fisica_y_grupo() -> void:
	assert_true(_caballo.get_collision_layer_value(4))
	var zona := _caballo.get_node("ZonaMontura") as Area2D
	assert_true(zona.is_in_group("interactuables"))
	assert_true(zona.get_collision_layer_value(3))
	assert_gt(_caballo.velocidad_montado, _jugador.velocidad)
	assert_gt(_caballo.velocidad_montado, _caballo.velocidad_paseo)


func test_sin_jinete_se_queda_quieto_mirando_abajo() -> void:
	assert_false(_caballo.tiene_jinete())
	assert_eq(_sprite.animation, &"quieto_abajo")


func test_sin_jinete_puede_pastar() -> void:
	_caballo.pastar()
	await wait_physics_frames(2)
	assert_eq(_sprite.animation, &"pastar")
	assert_eq(_caballo.velocity, Vector2.ZERO)


func test_montar_quita_el_control_al_jugador_y_lo_toma_el_caballo() -> void:
	await _montar()
	assert_true(_caballo.tiene_jinete())
	assert_true(_jugador.esta_entregado())
	assert_false(_jugador.control_manual)
	assert_false(_jugador.visible)


func test_el_jugador_sigue_la_posicion_del_caballo() -> void:
	await _montar()
	_caballo.entrada_externa = Vector2.RIGHT
	await wait_physics_frames(10)
	assert_gt(_caballo.global_position.x, 10.0)
	assert_eq(_jugador.global_position, _caballo.global_position)


func test_montado_se_mueve_a_velocidad_montado() -> void:
	await _montar()
	_caballo.entrada_externa = Vector2.RIGHT
	await wait_physics_frames(3)
	assert_almost_eq(_caballo.velocity.length(), _caballo.velocidad_montado, 0.01)


func test_montado_en_movimiento_elige_el_galope_segun_la_direccion() -> void:
	await _montar()
	var casos: Dictionary = {
		Vector2.RIGHT: &"montado_galope_derecha",
		Vector2.LEFT: &"montado_galope_izquierda",
		Vector2.UP: &"montado_galope_arriba",
		Vector2.DOWN: &"montado_galope_abajo",
	}
	for direccion: Vector2 in casos:
		_caballo.entrada_externa = direccion
		await wait_physics_frames(3)
		assert_eq(_sprite.animation, casos[direccion] as StringName)


func test_montado_y_detenido_elige_montado_quieto() -> void:
	await _montar()
	_caballo.entrada_externa = Vector2.LEFT
	await wait_physics_frames(3)
	_caballo.entrada_externa = Vector2.ZERO
	await wait_physics_frames(3)
	assert_eq(_sprite.animation, &"montado_quieto_izquierda")


func test_desmontar_devuelve_el_control_junto_al_caballo() -> void:
	await _montar()
	assert_true(_caballo.desmontar())
	assert_false(_caballo.tiene_jinete())
	assert_false(_jugador.esta_entregado())
	assert_true(_jugador.visible)
	var distancia: float = _jugador.global_position.distance_to(_caballo.global_position)
	assert_gt(distancia, 0.0)
	assert_lt(distancia, 48.0)


func test_desmontar_sin_jinete_no_hace_nada() -> void:
	assert_false(_caballo.desmontar())


func test_desmontar_busca_un_lugar_libre_si_un_muro_estorba() -> void:
	var muro := StaticBody2D.new()
	muro.collision_layer = 1
	var forma := CollisionShape2D.new()
	var caja := RectangleShape2D.new()
	caja.size = Vector2(16, 200)
	forma.shape = caja
	muro.add_child(forma)
	muro.position = Vector2(-28, 0)
	add_child_autofree(muro)
	await wait_physics_frames(2)
	await _montar()
	assert_true(_caballo.desmontar())
	assert_gt(_jugador.global_position.x, -10.0)


func test_interactuar_desde_el_jugador_monta_el_caballo() -> void:
	_jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)
	assert_true(_jugador.interactuar())
	assert_true(_caballo.tiene_jinete())


func test_interactuar_con_un_caballo_ocupado_no_hace_nada() -> void:
	await _montar()
	var otro := ESCENA_JUGADOR.instantiate() as Jugador
	otro.position = Vector2(-40, 0)
	add_child_autofree(otro)
	await wait_physics_frames(3)
	assert_false(_caballo.montar(otro))
	assert_false(otro.esta_entregado())
	assert_true(_jugador.esta_entregado())
	var zona := _caballo.get_node("ZonaMontura") as ZonaMontura
	assert_false(zona.interactuar())
	assert_true(_caballo.tiene_jinete())


func test_montado_no_se_usan_herramientas() -> void:
	var vista := ESCENA_PARCELA.instantiate() as ParcelaVista
	vista.position = Vector2(-72, 0)
	add_child_autofree(vista)
	_jugador.configurar_selector(
		FabricaSelectorHerramientas.crear(InventarioDePrueba.con_semillas())
	)
	_jugador.mirar_hacia(Vector2.LEFT)
	_jugador.seleccionar_herramienta(0)
	await wait_physics_frames(3)
	await _montar()
	assert_false(_jugador.usar_herramienta())
	assert_ne(vista.parcela.suelo, Parcela.Suelo.PREPARADA)
	_caballo.desmontar()
	await wait_physics_frames(3)
	assert_true(_jugador.usar_herramienta())
	assert_eq(vista.parcela.suelo, Parcela.Suelo.PREPARADA)


func test_pulsar_interactuar_montado_desmonta() -> void:
	await _montar()
	_caballo.control_manual = true
	await wait_physics_frames(2)
	var evento := InputEventAction.new()
	evento.action = &"interactuar"
	evento.pressed = true
	_caballo._unhandled_input(evento)
	assert_false(_caballo.tiene_jinete())


func _crear_muro(posicion: Vector2, tamano: Vector2) -> void:
	var muro := StaticBody2D.new()
	muro.collision_layer = 1
	var forma := CollisionShape2D.new()
	var caja := RectangleShape2D.new()
	caja.size = tamano
	forma.shape = caja
	muro.add_child(forma)
	muro.position = posicion
	add_child_autofree(muro)


func test_si_el_jugador_recupera_el_control_por_fuera_el_caballo_lo_suelta() -> void:
	await _montar()
	_jugador.recuperar_control(Vector2(100, 0))
	assert_false(_caballo.tiene_jinete())
	_caballo.entrada_externa = Vector2.RIGHT
	await wait_physics_frames(10)
	assert_eq(_jugador.global_position, Vector2(100, 0))
	assert_ne(_jugador.global_position, _caballo.global_position)


func test_desmontar_sin_ningun_hueco_conserva_al_jinete() -> void:
	await _montar()
	_caballo.collision_mask = 0
	_crear_muro(Vector2.ZERO, Vector2(400, 400))
	await wait_physics_frames(2)
	assert_false(_caballo.desmontar())
	assert_true(_caballo.tiene_jinete())
	assert_true(_jugador.esta_entregado())


func test_desmontar_usa_otra_direccion_o_mas_lejos_si_lo_cercano_esta_ocupado() -> void:
	await _montar()
	_caballo.collision_mask = 0
	_crear_muro(Vector2(0, 0), Vector2(70, 70))
	await wait_physics_frames(2)
	assert_true(_caballo.desmontar())
	assert_gt(_jugador.global_position.distance_to(_caballo.global_position), 34.0)


func test_montado_no_atraviesa_un_muro() -> void:
	_crear_muro(Vector2(60, 0), Vector2(16, 200))
	await wait_physics_frames(2)
	await _montar()
	_caballo.entrada_externa = Vector2.RIGHT
	await wait_physics_frames(40)
	assert_lt(_caballo.global_position.x, 40.0)
