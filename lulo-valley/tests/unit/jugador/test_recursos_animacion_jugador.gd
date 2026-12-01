extends GutTest

const FRAMES: SpriteFrames = preload("res://assets/sprites/jugador/jugador_frames.tres")
const HOJA: Texture2D = preload("res://assets/sprites/jugador/jugador_hoja.png")
const DIRECCIONES: Array[String] = ["abajo", "arriba", "izquierda", "derecha"]
const CUADROS: Dictionary = {"quieto": 2, "caminar": 4, "usar": 3}


func test_la_hoja_tiene_el_tamano_esperado() -> void:
	assert_eq(HOJA.get_size(), Vector2(128, 384))


func test_existen_todas_las_animaciones_con_sus_cuadros() -> void:
	for anim: String in CUADROS:
		for dir in DIRECCIONES:
			var nombre := StringName("%s_%s" % [anim, dir])
			assert_true(FRAMES.has_animation(nombre), "falta %s" % nombre)
			assert_eq(FRAMES.get_frame_count(nombre), CUADROS[anim] as int, str(nombre))


func test_quieto_y_caminar_hacen_bucle_y_usar_no() -> void:
	for dir in DIRECCIONES:
		assert_true(FRAMES.get_animation_loop(StringName("quieto_%s" % dir)))
		assert_true(FRAMES.get_animation_loop(StringName("caminar_%s" % dir)))
		assert_false(FRAMES.get_animation_loop(StringName("usar_%s" % dir)))


func test_los_cuadros_son_de_32_por_32() -> void:
	var textura := FRAMES.get_frame_texture(&"caminar_abajo", 3)
	assert_eq(textura.get_size(), Vector2(32, 32))


func test_cada_cuadro_tiene_pixeles_dibujados() -> void:
	var imagen := HOJA.get_image()
	for fila in 12:
		var columnas: int = 4 if fila >= 4 and fila < 8 else (3 if fila >= 8 else 2)
		for columna in columnas:
			var region := imagen.get_region(Rect2i(columna * 32, fila * 32, 32, 32))
			assert_false(region.is_invisible(), "cuadro vacío %d,%d" % [columna, fila])
