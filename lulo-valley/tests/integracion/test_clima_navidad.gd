extends GutTest

const ESCENA: PackedScene = preload("res://scenes/clima/clima_navidad.tscn")

var _datos: DatosClimaNavidad


func before_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	_datos = DatosClimaNavidad.new()
	_datos.duracion_subida = 0.1
	_datos.duracion_sostenida = 0.1
	_datos.duracion_bajada = 0.1
	_datos.intervalo_rafaga_min = 50.0
	_datos.intervalo_rafaga_max = 50.0


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func _clima() -> ClimaNavidad:
	var clima := ESCENA.instantiate() as ClimaNavidad
	clima.datos = _datos
	add_child_autofree(clima)
	return clima


func test_la_escena_carga_con_bolas_hilos_y_temporizador() -> void:
	var clima: ClimaNavidad = _clima()
	assert_not_null(clima.get_node("Bolas") as CPUParticles2D)
	assert_not_null(clima.get_node("Hilos") as CPUParticles2D)
	assert_not_null(clima.get_node("TemporizadorRafaga") as Timer)


func test_las_bolas_emiten_con_la_cantidad_y_colores_de_los_datos() -> void:
	var bolas := _clima().get_node("Bolas") as CPUParticles2D
	assert_true(bolas.emitting)
	assert_eq(bolas.amount, _datos.cantidad_bolas)
	assert_not_null(bolas.texture)
	assert_not_null(bolas.color_initial_ramp)
	assert_gt(bolas.color_initial_ramp.get_point_count(), 3)


func test_las_bolas_giran_y_caen_segun_los_datos() -> void:
	var bolas := _clima().get_node("Bolas") as CPUParticles2D
	var media: float = (_datos.amortiguacion_min + _datos.amortiguacion_max) * 0.5
	assert_eq(bolas.angular_velocity_max, _datos.giro_max_grados)
	assert_eq(bolas.angular_velocity_min, -_datos.giro_max_grados)
	assert_almost_eq(bolas.gravity.y, _datos.velocidad_caida * media, 0.001)
	assert_eq(bolas.initial_velocity_max, _datos.velocidad_caida)
	assert_almost_eq(
		bolas.initial_velocity_min,
		_datos.velocidad_caida * _datos.proporcion_velocidad_caida_min,
		0.001
	)


func test_los_hilos_toman_su_velocidad_minima_de_los_datos() -> void:
	var hilos := _clima().get_node("Hilos") as CPUParticles2D
	var rapidez: float = _datos.viento_base.length() * _datos.factor_velocidad_hilos
	assert_almost_eq(hilos.initial_velocity_max, rapidez, 0.001)
	assert_almost_eq(
		hilos.initial_velocity_min, rapidez * _datos.proporcion_rapidez_hilos_min, 0.001
	)


func test_sin_ninguna_rafaga_el_viento_es_el_base() -> void:
	var clima: ClimaNavidad = _clima()
	assert_eq(clima.velocidad_viento, _datos.viento_base)


func test_una_rafaga_cambia_el_viento_y_avisa() -> void:
	var clima: ClimaNavidad = _clima()
	watch_signals(clima)
	clima.lanzar_rafaga(Vector2(90, 0))
	var umbral: float = _datos.viento_base.x + 20.0
	await wait_until(func() -> bool: return clima.velocidad_viento.x > umbral, 1.0)
	assert_signal_emitted(clima, "viento_cambiado")
	assert_gt(clima.velocidad_viento.x, umbral)


func test_el_viento_desvia_la_gravedad_de_las_bolas() -> void:
	var clima: ClimaNavidad = _clima()
	var bolas := clima.get_node("Bolas") as CPUParticles2D
	var antes: float = bolas.gravity.x
	clima.lanzar_rafaga(Vector2(90, 0))
	await wait_until(func() -> bool: return bolas.gravity.x > antes + 20.0, 1.0)
	assert_gt(bolas.gravity.x, antes)


func test_tras_la_rafaga_el_viento_vuelve_al_base() -> void:
	var clima: ClimaNavidad = _clima()
	clima.lanzar_rafaga(Vector2(90, 0))
	await wait_seconds(0.6)
	assert_almost_eq(clima.velocidad_viento.x, _datos.viento_base.x, 1.0)


func test_el_temporizador_lanza_rafagas_solo() -> void:
	_datos.intervalo_rafaga_min = 0.2
	_datos.intervalo_rafaga_max = 0.2
	var clima: ClimaNavidad = _clima()
	watch_signals(clima)
	await wait_for_signal(clima.rafaga_iniciada, 2.0)
	assert_signal_emitted(clima, "rafaga_iniciada")


func test_los_hilos_aparecen_con_viento_fuerte_y_no_con_calma() -> void:
	var clima: ClimaNavidad = _clima()
	var hilos := clima.get_node("Hilos") as CPUParticles2D
	clima.velocidad_viento = Vector2.ZERO
	assert_false(hilos.emitting)
	clima.velocidad_viento = Vector2(90, 0)
	assert_true(hilos.emitting)
	assert_gt(hilos.initial_velocity_max, 0.0)
	assert_almost_eq(hilos.direction.x, 1.0, 0.01)


func test_con_navidad_desactivada_el_clima_queda_oculto_y_quieto() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var clima: ClimaNavidad = _clima()
	assert_false(clima.visible)
	assert_eq(clima.process_mode, Node.PROCESS_MODE_DISABLED)


func test_el_clima_se_anuncia_como_fuente_de_viento() -> void:
	var clima: ClimaNavidad = _clima()
	assert_true(clima.is_in_group(ClimaNavidad.GRUPO_VIENTO))


func test_aplicar_datos_reconfigura_el_area_y_la_cantidad_de_bolas() -> void:
	var clima: ClimaNavidad = _clima()
	var amplios := DatosClimaNavidad.new()
	amplios.ancho_area = 600.0
	amplios.alto_area = 300.0
	amplios.cantidad_bolas = 120
	clima.aplicar_datos(amplios)
	var bolas := clima.get_node("Bolas") as CPUParticles2D
	assert_eq(clima.datos, amplios)
	assert_eq(bolas.amount, 120)
	assert_eq(bolas.emission_rect_extents.x, 300.0)


func test_mostrar_precipitacion_oculta_bolas_e_hilos_sin_apagar_el_clima() -> void:
	var clima: ClimaNavidad = _clima()
	clima.mostrar_precipitacion(false)
	assert_false((clima.get_node("Bolas") as CPUParticles2D).visible)
	assert_false((clima.get_node("Hilos") as CPUParticles2D).visible)
	assert_true(clima.visible)
	clima.mostrar_precipitacion(true)
	assert_true((clima.get_node("Bolas") as CPUParticles2D).visible)
