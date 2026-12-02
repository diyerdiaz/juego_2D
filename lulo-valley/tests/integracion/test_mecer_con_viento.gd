extends GutTest

const PASO: float = 0.1
const PASOS_DE_ASENTAMIENTO: int = 80
const ESCENA_CLIMA: PackedScene = preload("res://scenes/clima/clima_navidad.tscn")

var _sprite: Sprite2D
var _mecer: MecerConViento


func before_each() -> void:
	_sprite = Sprite2D.new()
	_mecer = MecerConViento.new()
	_mecer.objetivo = _sprite
	_sprite.add_child(_mecer)
	add_child_autofree(_sprite)


func _asentar() -> void:
	for i: int in PASOS_DE_ASENTAMIENTO:
		_mecer.actualizar(PASO)


func test_sin_viento_el_skew_es_cero() -> void:
	_asentar()
	assert_almost_eq(_sprite.skew, 0.0, 0.0001)


func test_con_viento_a_la_derecha_el_skew_es_positivo() -> void:
	_mecer.recibir_viento(Vector2(80, 0))
	_asentar()
	assert_gt(_sprite.skew, 0.01)


func test_con_viento_a_la_izquierda_el_skew_es_negativo() -> void:
	_mecer.recibir_viento(Vector2(-80, 0))
	_asentar()
	assert_lt(_sprite.skew, -0.01)


func test_el_skew_nunca_pasa_de_la_inclinacion_maxima() -> void:
	_mecer.recibir_viento(Vector2(100000, 0))
	_asentar()
	assert_lte(absf(_sprite.skew), _mecer.inclinacion_maxima + 0.0001)


func test_el_cambio_es_suave_no_instantaneo() -> void:
	_mecer.recibir_viento(Vector2(80, 0))
	_mecer.actualizar(PASO)
	var objetivo: float = _mecer.inclinacion_para(Vector2(80, 0))
	assert_gt(_sprite.skew, 0.0)
	assert_lt(_sprite.skew, objetivo)


func test_al_calmarse_el_viento_vuelve_a_cero() -> void:
	_mecer.recibir_viento(Vector2(80, 0))
	_asentar()
	_mecer.recibir_viento(Vector2.ZERO)
	_asentar()
	assert_almost_eq(_sprite.skew, 0.0, 0.001)


func test_escucha_la_senal_de_viento_de_una_fuente() -> void:
	var clima := ClimaNavidad.new()
	clima.name = "ClimaFalso"
	var fuente_viento := _mecer
	fuente_viento.conectar_fuente(clima)
	clima.viento_cambiado.emit(Vector2(70, 0))
	assert_eq(_mecer.fuerza_viento, Vector2(70, 0))
	clima.free()


func _clima_en_arbol() -> ClimaNavidad:
	var clima := ESCENA_CLIMA.instantiate() as ClimaNavidad
	add_child_autofree(clima)
	return clima


func test_con_fuente_asignada_sigue_a_esa_y_no_a_la_primera_del_grupo() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var primera: ClimaNavidad = _clima_en_arbol()
	var asignada: ClimaNavidad = _clima_en_arbol()
	var mecer := MecerConViento.new()
	mecer.fuente = asignada
	var otro := Sprite2D.new()
	mecer.objetivo = otro
	otro.add_child(mecer)
	add_child_autofree(otro)
	asignada.velocidad_viento = Vector2(-70, 0)
	primera.velocidad_viento = Vector2(50, 0)
	assert_eq(mecer.fuerza_viento, Vector2(-70, 0))
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func test_conectar_la_misma_fuente_dos_veces_no_duplica_la_conexion() -> void:
	var clima := ClimaNavidad.new()
	_mecer.conectar_fuente(clima)
	_mecer.conectar_fuente(clima)
	assert_eq(clima.viento_cambiado.get_connections().size(), 1)
	clima.free()


func test_al_cambiar_de_fuente_se_desconecta_la_anterior() -> void:
	var anterior := ClimaNavidad.new()
	var nueva := ClimaNavidad.new()
	_mecer.conectar_fuente(anterior)
	_mecer.conectar_fuente(nueva)
	anterior.viento_cambiado.emit(Vector2(70, 0))
	assert_ne(_mecer.fuerza_viento, Vector2(70, 0))
	assert_eq(anterior.viento_cambiado.get_connections().size(), 0)
	anterior.free()
	nueva.free()


func test_la_fuerza_de_referencia_sale_de_los_datos_de_la_fuente() -> void:
	var clima := ClimaNavidad.new()
	clima.datos.fuerza_rafaga_max = 123.0
	_mecer.conectar_fuente(clima)
	assert_eq(_mecer.fuerza_referencia, 123.0)
	clima.free()


func test_sin_clima_reintenta_con_temporizador_y_conecta_cuando_aparece() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	var otro := Sprite2D.new()
	var mecer := MecerConViento.new()
	mecer.objetivo = otro
	mecer.intervalo_busqueda = 0.05
	otro.add_child(mecer)
	add_child_autofree(otro)
	var clima: ClimaNavidad = _clima_en_arbol()
	await wait_until(func() -> bool: return mecer.fuente == clima, 1.0)
	assert_eq(mecer.fuente, clima)
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
