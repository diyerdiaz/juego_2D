extends GutTest
## Modo acecho del Gruñón: se acerca a alguien (José o María) SIN robarlo, lo amenaza quieto y
## puede ser atrapado por el jugador (contacto o E) en el camino y ya junto a su víctima.

const ESCENA: PackedScene = preload("res://scenes/eventos/grunon.tscn")
const VELOCIDAD_RAPIDA: float = 4000.0
const VELOCIDAD_LENTA: float = 20.0

var _grunon: Grunon
var _victima: Node2D
var _escenario: Node2D


func before_each() -> void:
	_escenario = Node2D.new()
	add_child_autofree(_escenario)
	_victima = Node2D.new()
	_victima.position = Vector2(300, 100)
	_escenario.add_child(_victima)
	_grunon = ESCENA.instantiate() as Grunon
	_grunon.position = Vector2(0, 100)
	_escenario.add_child(_grunon)


func _llegar_hasta_la_victima() -> void:
	_grunon.velocidad_ir = VELOCIDAD_RAPIDA
	_grunon.acechar(_victima)
	await wait_until(func() -> bool: return _grunon.estado() == Grunon.Estado.AMENAZANDO, 2.0)


func test_al_acechar_se_va_acercando_en_ese_estado() -> void:
	_grunon.velocidad_ir = VELOCIDAD_LENTA
	_grunon.acechar(_victima)
	assert_eq(_grunon.estado(), Grunon.Estado.ACECHANDO)
	await wait_physics_frames(3)
	assert_gt(_grunon.position.x, 0.0)
	assert_eq(_grunon.estado(), Grunon.Estado.ACECHANDO)


func test_al_llegar_avisa_y_amenaza_sin_robar_a_la_victima() -> void:
	watch_signals(_grunon)
	await _llegar_hasta_la_victima()
	assert_eq(_grunon.estado(), Grunon.Estado.AMENAZANDO)
	assert_signal_emitted_with_parameters(_grunon, "objetivo_alcanzado", [_grunon, _victima])
	assert_eq(_victima.get_parent(), _escenario, "no se lleva a su víctima")
	assert_false(_grunon.lleva_regalo())


func test_amenazando_se_queda_quieto_cerca_de_la_victima() -> void:
	await _llegar_hasta_la_victima()
	var quieto: Vector2 = _grunon.position
	await wait_physics_frames(5)
	assert_eq(_grunon.position, quieto)
	assert_lt(_grunon.position.distance_to(_victima.position), Grunon.DISTANCIA_ACOSO + 1.0)


func test_amenazando_el_jugador_lo_atrapa_y_huye_sin_botin() -> void:
	await _llegar_hasta_la_victima()
	watch_signals(_grunon)
	assert_true(_grunon.interactuar())
	assert_signal_emitted_with_parameters(_grunon, "atrapado", [_grunon, null])
	assert_eq(_grunon.estado(), Grunon.Estado.ESCAPANDO)


func test_tambien_se_atrapa_mientras_todavia_se_acerca() -> void:
	_grunon.velocidad_ir = VELOCIDAD_LENTA
	_grunon.acechar(_victima)
	watch_signals(_grunon)
	assert_true(_grunon.atrapar())
	assert_signal_emit_count(_grunon, "atrapado", 1)
	assert_eq(_grunon.estado(), Grunon.Estado.ESCAPANDO)


func test_atrapado_en_acecho_desaparece_y_no_vuelve_a_atraparse() -> void:
	await _llegar_hasta_la_victima()
	var veces: Array[int] = [0]
	_grunon.atrapado.connect(func(_g: Grunon, _b: Node2D) -> void: veces[0] += 1)
	_grunon.atrapar()
	assert_false(_grunon.atrapar())
	await wait_until(func() -> bool: return not is_instance_valid(_grunon), 6.0)
	assert_eq(veces[0], 1)


func test_un_grunon_atrapado_ya_no_amenaza_aunque_la_victima_siga_cerca() -> void:
	await _llegar_hasta_la_victima()
	_grunon.atrapar()
	watch_signals(_grunon)
	await wait_physics_frames(3)
	assert_signal_not_emitted(_grunon, "objetivo_alcanzado")


func test_sin_acechar_no_se_puede_atrapar_como_antes() -> void:
	assert_false(_grunon.atrapar())
