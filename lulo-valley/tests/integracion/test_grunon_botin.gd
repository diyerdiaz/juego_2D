extends GutTest
## El Gruñón roba cualquier cosa (no solo regalos): lo usa la alborada con las cervezas.

const ESCENA: PackedScene = preload("res://scenes/eventos/grunon.tscn")
const ZONA: Rect2 = Rect2(0, 0, 400, 200)
const VELOCIDAD_RAPIDA: float = 4000.0

var _grunon: Grunon
var _botin: Node2D
var _escenario: Node2D


func before_each() -> void:
	_escenario = Node2D.new()
	add_child_autofree(_escenario)
	_botin = Node2D.new()
	_botin.position = Vector2(60, 60)
	_escenario.add_child(_botin)
	_grunon = ESCENA.instantiate() as Grunon
	_grunon.zona = ZONA
	_grunon.position = Vector2(200, 100)
	_escenario.add_child(_grunon)
	_grunon.velocidad_ir = VELOCIDAD_RAPIDA


func test_roba_un_nodo_cualquiera_y_lo_lleva_encima() -> void:
	_grunon.ir_por(_botin)
	await wait_until(func() -> bool: return _grunon.lleva_regalo(), 2.0)
	assert_eq(_grunon.botin_llevado(), _botin)
	assert_eq(_botin.get_parent(), _grunon)
	assert_null(_grunon.regalo_llevado(), "no es un regalo de Nochebuena")


func test_al_atraparlo_suelta_el_botin_y_lo_avisa() -> void:
	_grunon.ir_por(_botin)
	await wait_until(func() -> bool: return _grunon.lleva_regalo(), 2.0)
	watch_signals(_grunon)
	assert_true(_grunon.atrapar())
	assert_signal_emitted_with_parameters(_grunon, "atrapado", [_grunon, _botin])
	assert_eq(_botin.get_parent(), _escenario)
	assert_null(_grunon.botin_llevado())
