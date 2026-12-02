extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/velita_perdida.tscn")
const CAPA_INTERACTUABLES: int = 4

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
