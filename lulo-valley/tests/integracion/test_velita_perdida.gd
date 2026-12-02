extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/velita_perdida.tscn")
const CAPA_INTERACTUABLES: int = 4
const CAPA_JUGADOR: int = 2
## El jugador pasa cerca, sin tener que pararse justo encima ni mirarla de frente.
const DESFASE_PASO_CERCANO: Vector2 = Vector2(14, -4)
const ANCHO_MINIMO_ZONA: float = 32.0

var _velita: VelitaPerdida


func before_each() -> void:
	_velita = ESCENA.instantiate() as VelitaPerdida
	add_child_autofree(_velita)


func _luz() -> PointLight2D:
	return _velita.get_node("Luz") as PointLight2D


func test_es_interactuable_con_forma_de_colision() -> void:
	assert_true(_velita.is_in_group(&"interactuables"))
	assert_eq(_velita.collision_layer, CAPA_INTERACTUABLES)
	assert_not_null((_velita.get_node("CollisionShape2D") as CollisionShape2D).shape)


func test_se_ve_de_noche_con_luz_encendida_que_titila() -> void:
	assert_true(_luz().visible)
	assert_true(_velita.esta_titilando())
	var energias: Dictionary = {}
	for _vuelta in 30:
		await wait_seconds(0.05)
		energias[snappedf(_luz().energy, 0.01)] = true
	assert_gt(energias.size(), 1, "el destello varía con el tiempo")


func test_interactuar_la_recoge_avisa_una_vez_y_deja_de_ser_interactuable() -> void:
	watch_signals(_velita)
	assert_true(_velita.interactuar())
	assert_true(_velita.esta_recogida())
	assert_false(_velita.interactuar(), "no se recoge dos veces")
	assert_signal_emit_count(_velita, "recogida", 1)
	assert_signal_emitted_with_parameters(_velita, "recogida", [_velita])
	assert_false(_velita.is_in_group(&"interactuables"))
	assert_eq(_velita.collision_layer, 0)


func test_una_vez_recogida_desaparece_del_mapa() -> void:
	_velita.interactuar()
	await wait_physics_frames(1)
	assert_false(is_instance_valid(_velita), "la velita recogida fue liberada")


func test_cada_color_usa_su_propio_grupo_de_cuadros() -> void:
	for indice in Velita.CANTIDAD_COLORES:
		var otra := ESCENA.instantiate() as VelitaPerdida
		otra.color_indice = indice
		add_child_autofree(otra)
		var sprite := otra.get_node("Sprite2D") as Sprite2D
		var inicio: int = indice * Velita.CUADROS_POR_COLOR
		assert_between(sprite.frame, inicio + 1, inicio + Velita.CUADROS_POR_COLOR - 1)


func test_el_jugador_la_recoge_con_solo_pasarle_por_encima() -> void:
	var avisos: Array[VelitaPerdida] = []
	_velita.recogida.connect(avisos.append)
	var cuerpo := CharacterBody2D.new()
	cuerpo.collision_layer = CAPA_JUGADOR
	cuerpo.collision_mask = 0
	var forma := CollisionShape2D.new()
	var caja := RectangleShape2D.new()
	caja.size = Vector2(12, 10)
	forma.shape = caja
	cuerpo.add_child(forma)
	cuerpo.position = _velita.position + DESFASE_PASO_CERCANO
	add_child_autofree(cuerpo)
	await wait_physics_frames(3)
	assert_eq(avisos.size(), 1, "pasarle cerca la recoge una sola vez")


func test_un_cuerpo_que_no_es_el_jugador_no_la_recoge() -> void:
	watch_signals(_velita)
	var cuerpo := StaticBody2D.new()
	cuerpo.collision_layer = 1
	var forma := CollisionShape2D.new()
	var caja := RectangleShape2D.new()
	caja.size = Vector2(12, 10)
	forma.shape = caja
	cuerpo.add_child(forma)
	cuerpo.position = _velita.position
	add_child_autofree(cuerpo)
	await wait_physics_frames(3)
	assert_signal_emit_count(_velita, "recogida", 0)


func test_la_zona_para_recogerla_es_amplia() -> void:
	var forma := (_velita.get_node("CollisionShape2D") as CollisionShape2D).shape
	var rect: Rect2 = forma.get_rect()
	assert_gte(minf(rect.size.x, rect.size.y), ANCHO_MINIMO_ZONA)
