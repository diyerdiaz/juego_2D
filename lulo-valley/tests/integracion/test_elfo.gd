extends GutTest

const ESCENA: PackedScene = preload("res://scenes/entidades/elfo.tscn")
const ACCIONES_CON_ANIMACION: Array[StringName] = [
	&"quieto", &"rezar", &"cantar", &"aplaudir", &"tocar_instrumento", &"brindar"
]

var _elfo: Elfo


func before_each() -> void:
	_elfo = ESCENA.instantiate() as Elfo
	add_child_autofree(_elfo)


func _sprite() -> AnimatedSprite2D:
	return _elfo.get_node("AnimatedSprite2D") as AnimatedSprite2D


func test_el_elfo_mide_32_por_32() -> void:
	var frames: SpriteFrames = _sprite().sprite_frames
	var textura: Texture2D = frames.get_frame_texture(&"rezar", 0)
	assert_eq(textura.get_size(), Vector2(32, 32))


func test_tiene_todas_las_animaciones_con_varios_cuadros() -> void:
	var frames: SpriteFrames = _sprite().sprite_frames
	for nombre: StringName in ACCIONES_CON_ANIMACION:
		assert_true(frames.has_animation(nombre), "falta %s" % nombre)
		assert_gte(frames.get_frame_count(nombre), 2, nombre)
		assert_true(frames.get_animation_loop(nombre), nombre)


func test_cada_accion_pone_su_animacion() -> void:
	for nombre: StringName in ACCIONES_CON_ANIMACION:
		assert_true(_elfo.actuar(nombre))
		assert_eq(_elfo.animacion(), nombre)
		assert_eq(_sprite().animation, nombre)
		assert_true(_sprite().is_playing())


func test_una_accion_desconocida_se_rechaza_y_no_cambia_la_animacion() -> void:
	_elfo.actuar(&"rezar")
	assert_false(_elfo.actuar(&"bailar"))
	assert_eq(_elfo.animacion(), &"rezar")


func test_hay_seis_variantes_con_ropa_distinta() -> void:
	assert_eq(_elfo.cantidad_variantes(), 6)
	var imagenes: Array[Image] = []
	for variante in _elfo.cantidad_variantes():
		_elfo.variante = variante
		var imagen: Image = _sprite().sprite_frames.get_frame_texture(&"rezar", 0).get_image()
		for otra: Image in imagenes:
			assert_ne(imagen.get_data(), otra.get_data(), "variante %d repetida" % variante)
		imagenes.append(imagen)


func test_cambiar_de_variante_conserva_la_animacion() -> void:
	_elfo.actuar(&"cantar")
	_elfo.variante = 3
	assert_eq(_elfo.animacion(), &"cantar")
	assert_true(_sprite().is_playing())


func test_la_variante_se_ajusta_al_rango() -> void:
	_elfo.variante = 99
	assert_between(_elfo.variante, 0, _elfo.cantidad_variantes() - 1)


func test_decir_muestra_un_globo_con_la_frase() -> void:
	var globo: GloboDialogo = _elfo.decir("¡Ven, ven, ven!", 1.0)
	assert_not_null(globo)
	assert_eq(globo.texto(), "¡Ven, ven, ven!")
	assert_eq(_elfo.globo_actual(), globo)
	assert_eq(globo.get_parent(), _elfo)


func test_una_frase_nueva_reemplaza_al_globo_anterior() -> void:
	var primero: GloboDialogo = _elfo.decir("Uno", 5.0)
	var segundo: GloboDialogo = _elfo.decir("Dos", 5.0)
	await wait_process_frames(2)
	assert_false(is_instance_valid(primero))
	assert_eq(_elfo.globo_actual(), segundo)


func test_una_frase_vacia_no_crea_globo() -> void:
	assert_null(_elfo.decir("", 1.0))
	assert_null(_elfo.globo_actual())
