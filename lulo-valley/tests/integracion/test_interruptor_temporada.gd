extends GutTest


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func _armar(cuerpo: bool) -> Dictionary:
	var objetivo: Node2D = StaticBody2D.new() if cuerpo else Node2D.new()
	if cuerpo:
		(objetivo as StaticBody2D).collision_layer = 1
	var interruptor := InterruptorTemporada.new()
	interruptor.objetivo = objetivo
	objetivo.add_child(interruptor)
	return {"objetivo": objetivo, "interruptor": interruptor}


func test_con_navidad_activa_el_objetivo_se_ve_y_procesa() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var armado: Dictionary = _armar(false)
	var objetivo := armado["objetivo"] as Node2D
	add_child_autofree(objetivo)
	assert_true(objetivo.visible)
	assert_ne(objetivo.process_mode, Node.PROCESS_MODE_DISABLED)


func test_con_navidad_desactivada_el_objetivo_se_oculta_y_se_detiene() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var armado: Dictionary = _armar(false)
	var objetivo := armado["objetivo"] as Node2D
	add_child_autofree(objetivo)
	assert_false(objetivo.visible)
	assert_eq(objetivo.process_mode, Node.PROCESS_MODE_DISABLED)


func test_desactivada_un_cuerpo_pierde_su_colision() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var objetivo := _armar(true)["objetivo"] as StaticBody2D
	add_child_autofree(objetivo)
	assert_eq(objetivo.collision_layer, 0)


func test_al_reactivarse_recupera_visibilidad_y_colision() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var armado: Dictionary = _armar(true)
	var objetivo := armado["objetivo"] as StaticBody2D
	add_child_autofree(objetivo)
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	(armado["interruptor"] as InterruptorTemporada).aplicar()
	assert_true(objetivo.visible)
	assert_eq(objetivo.collision_layer, 1)


func test_aplicar_emite_la_senal_con_el_estado() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var armado: Dictionary = _armar(false)
	var interruptor := armado["interruptor"] as InterruptorTemporada
	add_child_autofree(armado["objetivo"] as Node2D)
	watch_signals(interruptor)
	interruptor.aplicar()
	assert_signal_emitted_with_parameters(interruptor, "temporada_aplicada", [true])


func test_reevalua_la_temporada_con_el_temporizador() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var objetivo := Node2D.new()
	var interruptor := InterruptorTemporada.new()
	interruptor.objetivo = objetivo
	interruptor.intervalo_reevaluacion = 0.05
	objetivo.add_child(interruptor)
	add_child_autofree(objetivo)
	assert_false(objetivo.visible)
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	await wait_until(func() -> bool: return objetivo.visible, 1.0)
	assert_true(objetivo.visible)


func test_restaura_la_colision_de_los_hijos_con_su_capa_original() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var objetivo := Node2D.new()
	var hijo := Area2D.new()
	hijo.collision_layer = 4
	objetivo.add_child(hijo)
	var interruptor := InterruptorTemporada.new()
	interruptor.objetivo = objetivo
	objetivo.add_child(interruptor)
	add_child_autofree(objetivo)
	assert_eq(hijo.collision_layer, 0)
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	interruptor.aplicar()
	assert_eq(hijo.collision_layer, 4)


func _armar_invertido() -> Dictionary:
	var armado: Dictionary = _armar(true)
	(armado["interruptor"] as InterruptorTemporada).invertido = true
	return armado


func test_invertido_en_navidad_se_oculta_y_pierde_la_colision() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var objetivo := _armar_invertido()["objetivo"] as StaticBody2D
	add_child_autofree(objetivo)
	assert_false(objetivo.visible)
	assert_eq(objetivo.process_mode, Node.PROCESS_MODE_DISABLED)
	assert_eq(objetivo.collision_layer, 0)


func test_invertido_fuera_de_navidad_se_ve_con_su_colision() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var objetivo := _armar_invertido()["objetivo"] as StaticBody2D
	add_child_autofree(objetivo)
	assert_true(objetivo.visible)
	assert_eq(objetivo.collision_layer, 1)


func test_invertido_recupera_todo_al_terminar_la_temporada() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var armado: Dictionary = _armar_invertido()
	var objetivo := armado["objetivo"] as StaticBody2D
	add_child_autofree(objetivo)
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	(armado["interruptor"] as InterruptorTemporada).aplicar()
	assert_true(objetivo.visible)
	assert_eq(objetivo.collision_layer, 1)
	assert_ne(objetivo.process_mode, Node.PROCESS_MODE_DISABLED)


func test_el_interruptor_se_une_al_grupo_estacionales() -> void:
	var armado: Dictionary = _armar(false)
	add_child_autofree(armado["objetivo"] as Node2D)
	assert_true((armado["interruptor"] as InterruptorTemporada).is_in_group(&"estacionales"))
