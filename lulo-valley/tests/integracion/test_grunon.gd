extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/grunon.tscn")
const ESCENA_REGALO: PackedScene = preload("res://scenes/eventos/regalo.tscn")
const ZONA: Rect2 = Rect2(0, 0, 400, 200)
const CAPA_JUGADOR: int = 2
const VELOCIDAD_RAPIDA: float = 4000.0

var _grunon: Grunon
var _regalo: Regalo
var _escenario: Node2D


func before_each() -> void:
	_escenario = Node2D.new()
	add_child_autofree(_escenario)
	_regalo = ESCENA_REGALO.instantiate() as Regalo
	_regalo.indice = 1
	_regalo.position = Vector2(60, 60)
	_escenario.add_child(_regalo)
	_grunon = ESCENA.instantiate() as Grunon
	_grunon.zona = ZONA
	_grunon.position = Vector2(200, 100)
	_escenario.add_child(_grunon)


func _perseguidor(en: Vector2) -> CharacterBody2D:
	var cuerpo := CharacterBody2D.new()
	cuerpo.collision_layer = CAPA_JUGADOR
	cuerpo.collision_mask = 0
	var forma := CollisionShape2D.new()
	var circulo := CircleShape2D.new()
	circulo.radius = 6.0
	forma.shape = circulo
	cuerpo.add_child(forma)
	cuerpo.position = en
	_escenario.add_child(cuerpo)
	return cuerpo


func _robar_el_regalo() -> void:
	_grunon.velocidad_ir = VELOCIDAD_RAPIDA
	_grunon.ir_por(_regalo)
	await wait_until(func() -> bool: return _grunon.lleva_regalo(), 2.0)


func test_nace_esperando_y_es_interactuable_con_e() -> void:
	assert_eq(_grunon.estado(), Grunon.Estado.ESPERANDO)
	assert_true(_grunon.is_in_group(Grunon.GRUPO_INTERACTUABLES))
	assert_eq(_grunon.collision_layer, Grunon.CAPA_INTERACTUABLES)


func test_la_variante_elige_el_pelaje_de_la_hoja() -> void:
	var sprite := _grunon.get_node("Sprite2D") as Sprite2D
	_grunon.variante = 2
	assert_eq(sprite.frame / Grunon.CUADROS_DE_PASO, 2)


func test_va_por_su_regalo_y_se_lo_lleva_encima() -> void:
	watch_signals(_grunon)
	await _robar_el_regalo()
	assert_true(_grunon.lleva_regalo())
	assert_eq(_regalo.get_parent(), _grunon)
	assert_eq(_grunon.estado(), Grunon.Estado.HUYENDO)
	assert_signal_emit_count(_grunon, "regalo_robado", 1)


func test_mientras_va_por_el_regalo_no_se_le_puede_atrapar() -> void:
	_grunon.ir_por(_regalo)
	assert_false(_grunon.interactuar())
	assert_eq(_grunon.estado(), Grunon.Estado.YENDO_POR_REGALO)


func test_cargando_el_regalo_se_aleja_del_perseguidor() -> void:
	await _robar_el_regalo()
	_grunon.position = Vector2(200, 100)
	var perseguidor: CharacterBody2D = _perseguidor(Vector2(170, 100))
	var distancia_antes: float = _grunon.position.distance_to(perseguidor.position)
	await wait_physics_frames(30)
	assert_gt(_grunon.position.distance_to(perseguidor.position), distancia_antes + 10.0)


func test_huye_mas_despacio_que_el_jugador() -> void:
	var jugador := preload("res://scenes/entidades/jugador.tscn").instantiate() as Jugador
	assert_lt(_grunon.velocidad_huida, jugador.velocidad)
	jugador.free()


func test_sin_perseguidor_cerca_pasea_y_se_queda_en_la_zona() -> void:
	await _robar_el_regalo()
	var inicio: Vector2 = _grunon.position
	await wait_physics_frames(60)
	assert_ne(_grunon.position, inicio)
	assert_true(ZONA.has_point(_grunon.position))


func test_acosado_no_se_sale_de_la_zona() -> void:
	await _robar_el_regalo()
	_grunon.position = Vector2(395, 195)
	var perseguidor: CharacterBody2D = _perseguidor(Vector2(371, 171))
	for _vuelta in 20:
		await wait_physics_frames(5)
		perseguidor.position = _grunon.position + Vector2(-24, -24)
		assert_true(ZONA.grow(0.5).has_point(_grunon.position), "%s" % _grunon.position)


func test_interactuar_cuando_lleva_el_regalo_lo_atrapa_y_lo_suelta() -> void:
	await _robar_el_regalo()
	watch_signals(_grunon)
	assert_true(_grunon.interactuar())
	assert_signal_emitted_with_parameters(_grunon, "atrapado", [_grunon, _regalo])
	assert_false(_grunon.lleva_regalo())
	assert_eq(_regalo.get_parent(), _escenario)
	assert_eq(_grunon.estado(), Grunon.Estado.ESCAPANDO)
	assert_false(_grunon.interactuar(), "solo se atrapa una vez")


func test_al_ser_atrapado_deja_de_ser_interactuable() -> void:
	await _robar_el_regalo()
	_grunon.atrapar()
	assert_false(_grunon.is_in_group(Grunon.GRUPO_INTERACTUABLES))
	assert_eq(_grunon.collision_layer, 0)


func test_el_contacto_con_el_jugador_lo_atrapa() -> void:
	await _robar_el_regalo()
	watch_signals(_grunon)
	_perseguidor(_grunon.position)
	await wait_physics_frames(4)
	assert_signal_emit_count(_grunon, "atrapado", 1)


func test_el_contacto_no_atrapa_si_aun_no_tiene_el_regalo() -> void:
	_grunon.ir_por(_regalo)
	watch_signals(_grunon)
	_perseguidor(_grunon.position)
	await wait_physics_frames(4)
	assert_signal_not_emitted(_grunon, "atrapado")


func test_atrapado_huye_sin_el_regalo_y_desaparece() -> void:
	await _robar_el_regalo()
	_grunon.atrapar()
	var avisos: Array[int] = [0]
	_grunon.desaparecido.connect(func(_g: Grunon) -> void: avisos[0] += 1)
	await wait_until(func() -> bool: return avisos[0] > 0, 4.0)
	assert_eq(avisos[0], 1)
	await wait_physics_frames(2)
	assert_false(is_instance_valid(_grunon) and _grunon.is_inside_tree())
	assert_true(is_instance_valid(_regalo), "el regalo se queda")


func test_escapar_con_el_regalo_se_lo_lleva_y_ambos_desaparecen() -> void:
	await _robar_el_regalo()
	_grunon.escapar_con_el_regalo()
	assert_eq(_grunon.estado(), Grunon.Estado.ESCAPANDO)
	await wait_for_signal(_grunon.desaparecido, 4.0)
	await wait_physics_frames(2)
	assert_false(is_instance_valid(_regalo))


func test_acelerar_multiplica_las_velocidades() -> void:
	var huida: float = _grunon.velocidad_huida
	var paseo: float = _grunon.velocidad_paseo
	_grunon.acelerar(2.0)
	assert_eq(_grunon.velocidad_huida, huida * 2.0)
	assert_eq(_grunon.velocidad_paseo, paseo * 2.0)


func test_con_una_ruta_de_escape_huye_hacia_su_primer_punto() -> void:
	await _robar_el_regalo()
	var salida := Vector2(380, 100)
	_grunon.ruta_de_escape = PackedVector2Array([salida, Vector2(450, 100)])
	var antes: float = _grunon.position.distance_to(salida)
	_grunon.atrapar()
	await wait_physics_frames(10)
	assert_lt(_grunon.position.distance_to(salida), antes)
