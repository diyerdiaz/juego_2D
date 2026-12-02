extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/velita.tscn")
const CUADROS_POR_COLOR: int = 3
const COLORES: int = 4

var _velita: Velita


func before_each() -> void:
	_velita = ESCENA.instantiate() as Velita
	add_child_autofree(_velita)


func _sprite() -> Sprite2D:
	return _velita.get_node("Sprite2D") as Sprite2D


func _luz() -> PointLight2D:
	return _velita.get_node("Luz") as PointLight2D


func test_nace_apagada_y_no_es_interactuable() -> void:
	assert_false(_velita.esta_encendida())
	assert_false(_velita.is_in_group(&"interactuables"), "solo los elfos la prenden")
	assert_eq(_velita.collision_layer, 0)
	assert_false(_velita.has_method(&"interactuar"))
	assert_false(_luz().visible)
	assert_eq(_sprite().frame, 0)


func test_tiene_forma_de_colision() -> void:
	var forma := _velita.get_node("CollisionShape2D") as CollisionShape2D
	assert_not_null(forma.shape)


func test_encender_la_prende_y_avisa_una_sola_vez() -> void:
	watch_signals(_velita)
	assert_true(_velita.encender())
	assert_true(_velita.esta_encendida())
	assert_false(_velita.encender(), "encender otra vez no hace nada")
	assert_signal_emit_count(_velita, "encendida", 1)
	assert_signal_emitted_with_parameters(_velita, "encendida", [_velita])


func test_encendida_muestra_llama_luz_y_deja_de_ser_interactuable() -> void:
	_velita.encender()
	assert_gt(_sprite().frame, 0)
	assert_true(_luz().visible)
	assert_false(_velita.is_in_group(&"interactuables"))
	assert_eq(_velita.collision_layer, 0)


func test_encendida_por_un_elfo_no_responde_a_la_tecla_e() -> void:
	_velita.encender()
	assert_false(_velita.has_method(&"interactuar"))
	assert_false(_velita.is_in_group(&"interactuables"))


func test_la_llama_titila_cambiando_de_cuadro_y_de_intensidad() -> void:
	_velita.encender()
	assert_true(_velita.esta_titilando())
	var cuadros: Dictionary = {}
	var energias: Dictionary = {}
	for _vuelta in 40:
		await wait_seconds(0.05)
		cuadros[_sprite().frame] = true
		energias[snappedf(_luz().energy, 0.01)] = true
	assert_gt(cuadros.size(), 1, "alterna los cuadros de la llama")
	assert_gt(energias.size(), 1, "la luz varía")


func test_cada_color_usa_su_propio_grupo_de_cuadros() -> void:
	for indice in COLORES:
		var otra := ESCENA.instantiate() as Velita
		otra.color_indice = indice
		add_child_autofree(otra)
		var sprite := otra.get_node("Sprite2D") as Sprite2D
		assert_eq(sprite.frame, indice * CUADROS_POR_COLOR)
		otra.encender()
		assert_between(sprite.frame, indice * CUADROS_POR_COLOR + 1, indice * CUADROS_POR_COLOR + 2)


func test_un_color_fuera_de_rango_se_ajusta() -> void:
	_velita.color_indice = COLORES + 5
	assert_eq(_velita.color_indice, COLORES - 1)
