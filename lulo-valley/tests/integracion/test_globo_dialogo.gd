extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/globo_dialogo.tscn")


func _crear() -> GloboDialogo:
	var globo := ESCENA.instantiate() as GloboDialogo
	add_child_autofree(globo)
	return globo


func test_usa_un_label_con_la_fuente_por_defecto() -> void:
	var globo := _crear()
	var etiqueta := globo.get_node("Panel/Etiqueta") as Label
	assert_not_null(etiqueta)
	assert_false(etiqueta.has_theme_font_override("font"))


func test_muestra_el_texto() -> void:
	var globo := _crear()
	globo.mostrar("Tutaina tuturumá", 1.0)
	assert_eq(globo.texto(), "Tutaina tuturumá")


func test_aparece_con_un_desvanecimiento_de_entrada() -> void:
	var globo := _crear()
	globo.mostrar("Hola", 2.0)
	assert_eq(globo.modulate.a, 0.0)
	await wait_seconds(0.5)
	assert_eq(globo.modulate.a, 1.0, "ya esta visible")
	assert_true(globo.esta_visible_ahora())


func test_se_desvanece_y_se_elimina_al_terminar() -> void:
	var globo := _crear()
	var avisos: Array[bool] = []
	globo.desaparecido.connect(func() -> void: avisos.append(true))
	globo.mostrar("Hola", 0.8)
	await wait_for_signal(globo.desaparecido, 3.0)
	assert_eq(avisos.size(), 1, "avisa que desaparecio")
	await wait_process_frames(2)
	assert_false(is_instance_valid(globo))


func test_a_la_mitad_de_la_duracion_sigue_visible() -> void:
	var globo := _crear()
	globo.mostrar("Hola", 2.0)
	await wait_seconds(1.0)
	assert_true(is_instance_valid(globo))
	assert_true(globo.esta_visible_ahora())


func test_queda_centrado_encima_de_su_origen() -> void:
	var globo := _crear()
	globo.mostrar("Benignísimo Dios de infinita caridad…", 1.0)
	await wait_process_frames(3)
	var panel := globo.get_node("Panel") as Control
	assert_almost_eq(panel.position.x + panel.size.x / 2.0, 0.0, 1.0)
	assert_almost_eq(panel.position.y + panel.size.y, 0.0, 12.0)


func test_un_texto_largo_se_ajusta_en_varias_lineas() -> void:
	var globo := _crear()
	globo.mostrar("Ven a nuestras almas, Jesús, ven, no tardes tanto", 1.0)
	await wait_process_frames(3)
	var panel := globo.get_node("Panel") as Control
	assert_lte(panel.size.x, GloboDialogo.ANCHO_MAXIMO + 16.0)


func test_un_texto_largo_no_crece_demasiado_en_altura() -> void:
	var globo := _crear()
	globo.mostrar("Ven a nuestras almas, Jesús, ven, no tardes tanto", 1.0)
	await wait_process_frames(3)
	var panel := globo.get_node("Panel") as Control
	assert_lt(panel.size.y, 60.0, "pocas lineas, no una letra por linea")


func test_el_texto_se_reparte_en_lineas_que_caben_en_el_ancho_maximo() -> void:
	var globo := _crear()
	globo.mostrar("Ven a nuestras almas, Jesús, ven, no tardes tanto", 1.0)
	var etiqueta := globo.get_node("Panel/Etiqueta") as Label
	var lineas: PackedStringArray = etiqueta.text.split("\n")
	assert_eq(globo.texto(), "Ven a nuestras almas, Jesús, ven, no tardes tanto")
	assert_gt(lineas.size(), 1)
	assert_lt(lineas.size(), 6)
