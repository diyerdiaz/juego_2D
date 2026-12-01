extends GutTest

const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")
const ESCENA_PARCELA: PackedScene = preload("res://scenes/agricultura/parcela.tscn")

var _jugador: Jugador
var _vista: ParcelaVista
var _inventario: Inventario


func before_each() -> void:
	_vista = ESCENA_PARCELA.instantiate() as ParcelaVista
	_vista.position = Vector2(16, 16)
	add_child_autofree(_vista)
	_jugador = ESCENA_JUGADOR.instantiate() as Jugador
	_jugador.position = Vector2(-8, 16)
	add_child_autofree(_jugador)
	_inventario = InventarioDePrueba.con_semillas()
	_jugador.configurar_selector(FabricaSelectorHerramientas.crear(_inventario))
	_jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)


func after_each() -> void:
	Input.action_release("mover_derecha")
	Input.action_release("mover_abajo")
	Input.action_release("mover_izquierda")


func _esperar_libre() -> void:
	await wait_until(func() -> bool: return not _jugador.movimiento_bloqueado, 2.0)


func test_configuracion_de_fisica() -> void:
	assert_true(_jugador.get_collision_layer_value(2))
	assert_eq(_jugador.velocidad, 120.0)
	var zona := _jugador.get_node("ZonaInteraccion") as Area2D
	assert_true(zona.get_collision_mask_value(3))
	assert_eq(zona.position, Vector2(24, 0))


func test_la_zona_se_coloca_hacia_donde_mira() -> void:
	var zona := _jugador.get_node("ZonaInteraccion") as Area2D
	_jugador.mirar_hacia(Vector2.UP)
	assert_eq(zona.position, Vector2(0, -24))
	_jugador.mirar_hacia(Vector2.LEFT)
	assert_eq(zona.position, Vector2(-24, 0))


func test_resalta_la_parcela_de_enfrente() -> void:
	var resaltado := _vista.get_node("Resaltado") as Sprite2D
	assert_true(resaltado.visible)
	_jugador.mirar_hacia(Vector2.LEFT)
	await wait_physics_frames(3)
	assert_false(resaltado.visible)


func test_prepara_siembra_y_riega_con_usar_herramienta() -> void:
	_jugador.seleccionar_herramienta(0)
	assert_true(_jugador.usar_herramienta())
	assert_eq(_vista.parcela.suelo, Parcela.Suelo.PREPARADA)
	await _esperar_libre()
	_jugador.seleccionar_herramienta(1)
	assert_true(_jugador.usar_herramienta())
	assert_not_null(_vista.parcela.planta)
	await _esperar_libre()
	_jugador.seleccionar_herramienta(2)
	assert_true(_jugador.usar_herramienta())
	assert_true(_vista.parcela.esta_humeda())


func test_siembra_descuenta_una_semilla_del_inventario() -> void:
	_jugador.seleccionar_herramienta(0)
	_jugador.usar_herramienta()
	await _esperar_libre()
	_jugador.seleccionar_herramienta(1)
	_jugador.usar_herramienta()
	assert_eq(_inventario.cantidad_de(_vista.parcela.cultivo.item_semilla), 9)


func test_el_jugador_cosecha_una_parcela_madura_y_el_inventario_aumenta() -> void:
	_vista.parcela.preparar()
	_vista.parcela.sembrar(InventarioDePrueba.LULO)
	_vista.parcela.planta.indice_etapa = InventarioDePrueba.LULO.etapas.size() - 1
	_jugador.seleccionar_herramienta(3)
	assert_true(_jugador.usar_herramienta())
	assert_eq(_inventario.cantidad_de(InventarioDePrueba.LULO.item_cosecha), 3)
	assert_eq(_vista.parcela.planta.indice_etapa, InventarioDePrueba.LULO.indice_etapa_tras_cosecha)


func test_la_tecla_4_selecciona_la_canasta() -> void:
	var evento := InputEventAction.new()
	evento.action = "herramienta_4"
	evento.pressed = true
	Input.parse_input_event(evento)
	await wait_physics_frames(2)
	assert_eq(_jugador.herramienta_actual().nombre, "Canasta")


func test_usar_herramienta_sin_parcela_enfrente_devuelve_false() -> void:
	_jugador.mirar_hacia(Vector2.LEFT)
	await wait_physics_frames(3)
	assert_false(_jugador.usar_herramienta())


func test_la_accion_de_entrada_usa_la_herramienta() -> void:
	var evento := InputEventAction.new()
	evento.action = "usar_herramienta"
	evento.pressed = true
	Input.parse_input_event(evento)
	await wait_physics_frames(2)
	assert_eq(_vista.parcela.suelo, Parcela.Suelo.PREPARADA)


func test_emite_herramienta_cambiada() -> void:
	watch_signals(_jugador)
	_jugador.seleccionar_herramienta(2)
	assert_signal_emitted(_jugador, "herramienta_cambiada")
	assert_eq(_jugador.herramienta_actual().nombre, "Regadera")


func test_se_mueve_con_la_entrada_y_recuerda_la_direccion() -> void:
	_jugador.position = Vector2(-200, -200)
	_jugador.mirar_hacia(Vector2.UP)
	Input.action_press("mover_derecha")
	await wait_physics_frames(5)
	Input.action_release("mover_derecha")
	assert_gt(_jugador.position.x, -200.0)
	assert_eq(_jugador.direccion_mirada, Vector2.RIGHT)
	await wait_physics_frames(2)
	assert_eq(_jugador.direccion_mirada, Vector2.RIGHT, "recuerda la última dirección")


func test_sin_selector_no_usa_herramienta() -> void:
	var otro := ESCENA_JUGADOR.instantiate() as Jugador
	otro.position = Vector2(-8, 16)
	add_child_autofree(otro)
	assert_false(otro.usar_herramienta())
	assert_null(otro.herramienta_actual())


func test_sin_control_manual_ignora_el_teclado_y_usa_la_entrada_externa() -> void:
	_jugador.position = Vector2(-200, -200)
	_jugador.control_manual = false
	Input.action_press("mover_izquierda")
	await wait_physics_frames(3)
	assert_eq(_jugador.position, Vector2(-200, -200))
	_jugador.entrada_externa = Vector2.RIGHT
	await wait_physics_frames(3)
	Input.action_release("mover_izquierda")
	assert_gt(_jugador.position.x, -200.0)
