extends GutTest

const ESCENA_CABALLO: PackedScene = preload("res://scenes/entidades/caballo.tscn")
const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")
const RUTA_NORMAL: String = "res://assets/sprites/caballo/caballo_frames.tres"
const RUTA_NAVIDAD: String = "res://assets/sprites/caballo/caballo_navidad_frames.tres"
const FECHA_DICIEMBRE: Dictionary = {"year": 2026, "month": 12, "day": 15}
const FECHA_JULIO: Dictionary = {"year": 2026, "month": 7, "day": 15}

var _caballo: Caballo
var _sprite: AnimatedSprite2D
var _normal: SpriteFrames
var _navidad: SpriteFrames


func before_each() -> void:
	_normal = load(RUTA_NORMAL) as SpriteFrames
	_navidad = load(RUTA_NAVIDAD) as SpriteFrames
	TemporadaNavidad.fecha_forzada = FECHA_JULIO


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	TemporadaNavidad.fecha_forzada = {}


func _crear_caballo() -> void:
	_caballo = ESCENA_CABALLO.instantiate() as Caballo
	_caballo.vagar = false
	_caballo.control_manual = false
	add_child_autofree(_caballo)
	_sprite = _caballo.get_node("AnimatedSprite2D") as AnimatedSprite2D
	await wait_physics_frames(2)


func _vista_previa(fecha: Dictionary) -> void:
	TemporadaNavidad.fecha_forzada = fecha
	get_tree().call_group(&"estacionales", "aplicar")


func test_fuera_de_temporada_el_caballo_lleva_la_hoja_normal() -> void:
	await _crear_caballo()
	assert_eq(_sprite.sprite_frames, _normal)


func test_en_temporada_el_caballo_usa_la_hoja_navidena() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_DICIEMBRE
	await _crear_caballo()
	assert_not_null(_navidad)
	assert_eq(_sprite.sprite_frames, _navidad)


func test_el_caballo_tiene_su_ropa_estacional_en_el_grupo() -> void:
	await _crear_caballo()
	var ropa: Node = _caballo.get_node_or_null("RopaEstacional")
	assert_not_null(ropa, "falta RopaEstacional")
	assert_true(ropa != null and ropa.is_in_group(&"estacionales"))


func test_la_vista_previa_f9_cambia_la_ropa_del_jinete_en_ambos_sentidos() -> void:
	await _crear_caballo()
	_vista_previa(FECHA_DICIEMBRE)
	assert_eq(_sprite.sprite_frames, _navidad)
	_vista_previa(FECHA_JULIO)
	assert_eq(_sprite.sprite_frames, _normal)


func test_forzar_modo_activado_viste_al_jinete_de_navidad() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	await _crear_caballo()
	assert_eq(_sprite.sprite_frames, _navidad)


func test_montado_conserva_animacion_y_cuadro_al_cambiar_de_ropa() -> void:
	await _crear_caballo()
	var jugador := ESCENA_JUGADOR.instantiate() as Jugador
	jugador.position = Vector2(-40, 0)
	add_child_autofree(jugador)
	await wait_physics_frames(2)
	assert_true(_caballo.montar(jugador))
	await wait_physics_frames(2)
	assert_eq(_sprite.animation, &"montado_quieto_abajo")
	_sprite.set_frame_and_progress(1, 0.5)
	_vista_previa(FECHA_DICIEMBRE)
	assert_eq(_sprite.sprite_frames, _navidad)
	assert_eq(_sprite.animation, &"montado_quieto_abajo")
	assert_eq(_sprite.frame, 1)
	assert_almost_eq(_sprite.frame_progress, 0.5, 0.001)
