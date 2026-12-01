extends GutTest

const FRAMES: SpriteFrames = preload("res://assets/sprites/caballo/caballo_frames.tres")
const HOJA: Texture2D = preload("res://assets/sprites/caballo/caballo_hoja.png")
const DIRECCIONES: Array[String] = ["abajo", "arriba", "izquierda", "derecha"]
const CUADROS: Dictionary = {
	"quieto": 2,
	"caminar": 4,
	"montado_quieto": 2,
	"montado_galope": 6,
}


func test_existen_todas_las_animaciones_con_sus_cuadros() -> void:
	for anim: String in CUADROS:
		for dir in DIRECCIONES:
			var nombre := StringName("%s_%s" % [anim, dir])
			assert_true(FRAMES.has_animation(nombre), "falta %s" % nombre)
			assert_eq(FRAMES.get_frame_count(nombre), CUADROS[anim] as int, str(nombre))


func test_existe_pastar_con_dos_cuadros() -> void:
	assert_true(FRAMES.has_animation(&"pastar"))
	assert_eq(FRAMES.get_frame_count(&"pastar"), 2)


func test_el_galope_va_a_12_fps_y_en_bucle() -> void:
	for dir in DIRECCIONES:
		var nombre := StringName("montado_galope_%s" % dir)
		assert_eq(FRAMES.get_animation_speed(nombre), 12.0)
		assert_true(FRAMES.get_animation_loop(nombre))


func test_los_cuadros_son_de_64_por_48() -> void:
	var textura := FRAMES.get_frame_texture(&"montado_galope_derecha", 5)
	assert_eq(textura.get_size(), Vector2(64, 48))


func test_todos_los_cuadros_tienen_pixeles_dibujados() -> void:
	var imagen: Image = HOJA.get_image()
	for nombre in FRAMES.get_animation_names():
		for cuadro in FRAMES.get_frame_count(nombre):
			var textura := FRAMES.get_frame_texture(nombre, cuadro) as AtlasTexture
			var region: Image = imagen.get_region(Rect2i(textura.region))
			assert_false(region.is_invisible(), "cuadro vacío %s %d" % [nombre, cuadro])


func test_los_cuadros_del_galope_son_distintos_entre_si() -> void:
	var imagen: Image = HOJA.get_image()
	var vistos: Array[PackedByteArray] = []
	for cuadro in 6:
		var textura := FRAMES.get_frame_texture(&"montado_galope_izquierda", cuadro) as AtlasTexture
		var datos: PackedByteArray = imagen.get_region(Rect2i(textura.region)).get_data()
		assert_false(vistos.has(datos), "cuadro %d repetido" % cuadro)
		vistos.append(datos)
