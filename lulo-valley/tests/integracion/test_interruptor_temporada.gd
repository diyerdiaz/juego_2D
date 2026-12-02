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
