extends GutTest

const NORMAL: Texture2D = preload("res://assets/sprites/pasto.png")
const NAVIDAD: Texture2D = preload("res://assets/sprites/navidad/pasto_nevado.png")
const AJENA: Texture2D = preload("res://assets/sprites/roca.png")


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func _armar(textura_inicial: Texture2D = NORMAL) -> Dictionary:
	var sprite := Sprite2D.new()
	sprite.texture = textura_inicial
	var estacional := TexturaEstacional.new()
	estacional.objetivo = sprite
	estacional.textura_normal = NORMAL
	estacional.textura_navidad = NAVIDAD
	sprite.add_child(estacional)
	return {"sprite": sprite, "estacional": estacional}


func test_con_navidad_activada_el_sprite_toma_la_textura_nevada() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var sprite := _armar()["sprite"] as Sprite2D
	add_child_autofree(sprite)
	assert_eq(sprite.texture, NAVIDAD)


func test_con_navidad_desactivada_conserva_la_textura_normal() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var sprite := _armar()["sprite"] as Sprite2D
	add_child_autofree(sprite)
	assert_eq(sprite.texture, NORMAL)


func test_si_la_temporada_cambia_se_reevalua_al_aplicar() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var armado: Dictionary = _armar()
	var sprite := armado["sprite"] as Sprite2D
	add_child_autofree(sprite)
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	(armado["estacional"] as TexturaEstacional).aplicar()
	assert_eq(sprite.texture, NORMAL)


func test_reevalua_sola_con_el_temporizador() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var armado: Dictionary = _armar()
	(armado["estacional"] as TexturaEstacional).intervalo_reevaluacion = 0.1
	var sprite := armado["sprite"] as Sprite2D
	add_child_autofree(sprite)
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	await wait_seconds(0.3)
	assert_eq(sprite.texture, NAVIDAD)


func test_una_textura_ajena_a_la_pareja_no_se_toca() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var sprite := _armar(AJENA)["sprite"] as Sprite2D
	add_child_autofree(sprite)
	assert_eq(sprite.texture, AJENA)


func test_si_otro_script_vuelve_a_poner_la_normal_se_reaplica_la_nevada() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var sprite := _armar()["sprite"] as Sprite2D
	add_child_autofree(sprite)
	sprite.texture = NORMAL
	assert_eq(sprite.texture, NAVIDAD)


func test_sin_objetivo_usa_al_padre() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var sprite := Sprite2D.new()
	sprite.texture = NORMAL
	var estacional := TexturaEstacional.new()
	estacional.textura_normal = NORMAL
	estacional.textura_navidad = NAVIDAD
	sprite.add_child(estacional)
	add_child_autofree(sprite)
	assert_eq(sprite.texture, NAVIDAD)


func test_sirve_para_otras_propiedades_como_la_textura_del_sendero() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var sendero := Sendero.new()
	sendero.textura = NORMAL
	var estacional := TexturaEstacional.new()
	estacional.propiedad = &"textura"
	estacional.textura_normal = NORMAL
	estacional.textura_navidad = NAVIDAD
	sendero.add_child(estacional)
	add_child_autofree(sendero)
	assert_eq(sendero.textura, NAVIDAD)


func test_una_pareja_con_normal_nula_activa_y_quita_el_extra() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var sendero := Sendero.new()
	var estacional := TexturaEstacional.new()
	estacional.propiedad = &"textura_borde"
	estacional.textura_navidad = NAVIDAD
	sendero.add_child(estacional)
	add_child_autofree(sendero)
	assert_eq(sendero.textura_borde, NAVIDAD)
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	estacional.aplicar()
	assert_null(sendero.textura_borde)


func test_avisa_con_una_senal_de_la_temporada_aplicada() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var armado: Dictionary = _armar()
	var estacional := armado["estacional"] as TexturaEstacional
	add_child_autofree(armado["sprite"] as Sprite2D)
	watch_signals(estacional)
	estacional.aplicar()
	assert_signal_emitted_with_parameters(estacional, "temporada_aplicada", [true])


func test_la_textura_estacional_se_une_al_grupo_estacionales() -> void:
	var armado: Dictionary = _armar()
	add_child_autofree(armado["sprite"] as Sprite2D)
	assert_true((armado["estacional"] as TexturaEstacional).is_in_group(&"estacionales"))
