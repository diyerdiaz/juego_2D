extends GutTest

const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")
const RUTA_NORMAL: String = "res://assets/sprites/jugador/jugador_frames.tres"
const RUTA_NAVIDAD: String = "res://assets/sprites/jugador/jugador_navidad_frames.tres"
const FECHA_DICIEMBRE: Dictionary = {"year": 2026, "month": 12, "day": 15}
const FECHA_JULIO: Dictionary = {"year": 2026, "month": 7, "day": 15}

var _jugador: Jugador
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


func _crear_jugador() -> void:
	_jugador = ESCENA_JUGADOR.instantiate() as Jugador
	_jugador.control_manual = false
	add_child_autofree(_jugador)
	_sprite = _jugador.get_node("AnimatedSprite2D") as AnimatedSprite2D
	await wait_physics_frames(2)


func _vista_previa(fecha: Dictionary) -> void:
	TemporadaNavidad.fecha_forzada = fecha
	get_tree().call_group(&"estacionales", "aplicar")


func test_fuera_de_temporada_lleva_la_ropa_normal() -> void:
	await _crear_jugador()
	assert_eq(_sprite.sprite_frames, _normal)


func test_en_temporada_lleva_la_ropa_navidena() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_DICIEMBRE
	await _crear_jugador()
	assert_eq(_sprite.sprite_frames, _navidad)


func test_forzar_modo_activado_viste_de_navidad() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA
	await _crear_jugador()
	assert_eq(_sprite.sprite_frames, _navidad)


func test_se_une_al_grupo_estacionales() -> void:
	await _crear_jugador()
	var ropa: Node = _jugador.get_node_or_null("RopaEstacional")
	assert_not_null(ropa, "falta RopaEstacional")
	assert_true(ropa != null and ropa.is_in_group(&"estacionales"))


func test_la_vista_previa_f9_cambia_la_ropa_al_instante_y_al_soltar() -> void:
	await _crear_jugador()
	_vista_previa(FECHA_DICIEMBRE)
	assert_eq(_sprite.sprite_frames, _navidad)
	_vista_previa(FECHA_JULIO)
	assert_eq(_sprite.sprite_frames, _normal)


func test_cambiar_de_ropa_no_reinicia_animacion_ni_cuadro() -> void:
	await _crear_jugador()
	_sprite.play(&"caminar_izquierda")
	_sprite.set_frame_and_progress(2, 0.5)
	_vista_previa(FECHA_DICIEMBRE)
	assert_eq(_sprite.animation, &"caminar_izquierda")
	assert_eq(_sprite.frame, 2)
	assert_almost_eq(_sprite.frame_progress, 0.5, 0.001)
	assert_true(_sprite.is_playing())


func test_cambiar_de_ropa_durante_usar_no_interrumpe_el_uso() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_DICIEMBRE
	await _crear_jugador()
	_jugador.herramienta_usada.emit(Vector2.DOWN)
	await wait_physics_frames(1)
	var cuadro: int = _sprite.frame
	_vista_previa(FECHA_JULIO)
	assert_eq(_sprite.animation, &"usar_abajo")
	assert_eq(_sprite.frame, cuadro)
	assert_true(_jugador.movimiento_bloqueado, "sigue en pleno uso")


func test_una_animacion_detenida_sigue_detenida_al_cambiar() -> void:
	await _crear_jugador()
	_sprite.play(&"usar_arriba")
	_sprite.pause()
	_vista_previa(FECHA_DICIEMBRE)
	assert_eq(_sprite.animation, &"usar_arriba")
	assert_false(_sprite.is_playing())


func test_aplicar_repetido_no_toca_el_sprite() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_DICIEMBRE
	await _crear_jugador()
	_sprite.set_frame_and_progress(1, 0.25)
	get_tree().call_group(&"estacionales", "aplicar")
	assert_eq(_sprite.frame, 1)
	assert_almost_eq(_sprite.frame_progress, 0.25, 0.001)
