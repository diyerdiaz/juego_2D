extends GutTest

const RUTA_NORMAL: String = "res://assets/sprites/caballo/caballo_frames.tres"
const RUTA_NAVIDAD: String = "res://assets/sprites/caballo/caballo_navidad_frames.tres"
const ROJO_GORRO := Color("c8281e")
const BLANCO_PELUCHE := Color("f4f4f4")
const VERDE_BUFANDA := Color("2f8f4e")
const CAMISA_AZUL := Color("3a6fc4")
const CAMISA_AZUL_SOMBRA := Color("2d559a")
const REGION_TODO: Rect2i = Rect2i(0, 0, 64, 48)
const REGION_CABEZA_JINETE: Rect2i = Rect2i(22, 0, 20, 12)
const REGION_CUELLO_JINETE: Rect2i = Rect2i(24, 8, 14, 8)
const REGION_TORSO_JINETE: Rect2i = Rect2i(24, 12, 14, 12)
const MONTADAS: Array[StringName] = [
	&"montado_quieto_abajo",
	&"montado_quieto_arriba",
	&"montado_quieto_izquierda",
	&"montado_quieto_derecha",
	&"montado_galope_abajo",
	&"montado_galope_arriba",
	&"montado_galope_izquierda",
	&"montado_galope_derecha",
]

var _normal: SpriteFrames
var _navidad: SpriteFrames


func before_all() -> void:
	_normal = load(RUTA_NORMAL) as SpriteFrames
	_navidad = load(RUTA_NAVIDAD) as SpriteFrames


func _imagen_cuadro(frames: SpriteFrames, animacion: StringName, cuadro: int) -> Image:
	var textura := frames.get_frame_texture(animacion, cuadro) as AtlasTexture
	return textura.atlas.get_image().get_region(Rect2i(textura.region))


func _cuenta(imagen: Image, color: Color, region: Rect2i) -> int:
	var total: int = 0
	for x: int in range(region.position.x, region.end.x):
		for y: int in range(region.position.y, region.end.y):
			if imagen.get_pixel(x, y).is_equal_approx(color):
				total += 1
	return total


## Color de cada pixel con alfa > 0 (el RGB bajo un pixel transparente no se ve ni importa).
func _pixeles_visibles(imagen: Image) -> Array[Color]:
	var colores: Array[Color] = []
	for y: int in imagen.get_height():
		for x: int in imagen.get_width():
			var color: Color = imagen.get_pixel(x, y)
			colores.append(color if color.a > 0.0 else Color(0, 0, 0, 0))
	return colores


func _es_montada(nombre: StringName) -> bool:
	return String(nombre).begins_with("montado")


func test_la_hoja_navidena_existe_y_es_otra_textura() -> void:
	assert_not_null(_navidad, "falta caballo_navidad_frames.tres")
	if _navidad == null:
		return
	var atlas := _navidad.get_frame_texture(&"quieto_abajo", 0) as AtlasTexture
	var atlas_normal := _normal.get_frame_texture(&"quieto_abajo", 0) as AtlasTexture
	assert_ne(atlas.atlas.resource_path, atlas_normal.atlas.resource_path)


func test_tiene_las_mismas_animaciones_cuadros_velocidad_y_bucle() -> void:
	if _navidad == null:
		fail_test("falta caballo_navidad_frames.tres")
		return
	var nombres: PackedStringArray = _normal.get_animation_names()
	assert_eq(_navidad.get_animation_names().size(), nombres.size())
	for nombre: StringName in nombres:
		assert_true(_navidad.has_animation(nombre), str(nombre))
		assert_eq(_navidad.get_frame_count(nombre), _normal.get_frame_count(nombre), str(nombre))
		assert_eq(_navidad.get_animation_speed(nombre), _normal.get_animation_speed(nombre))
		assert_eq(_navidad.get_animation_loop(nombre), _normal.get_animation_loop(nombre))


func test_el_caballo_sin_jinete_no_cambia_ni_un_pixel() -> void:
	if _navidad == null:
		fail_test("falta caballo_navidad_frames.tres")
		return
	for nombre: StringName in _normal.get_animation_names():
		if _es_montada(nombre):
			continue
		for cuadro: int in _normal.get_frame_count(nombre):
			var a: Image = _imagen_cuadro(_normal, nombre, cuadro)
			var b: Image = _imagen_cuadro(_navidad, nombre, cuadro)
			assert_eq(_pixeles_visibles(a), _pixeles_visibles(b), "%s #%d" % [nombre, cuadro])


func test_el_jinete_lleva_gorro_rojo_con_borde_blanco_en_todos_los_cuadros() -> void:
	if _navidad == null:
		fail_test("falta caballo_navidad_frames.tres")
		return
	for nombre: StringName in MONTADAS:
		for cuadro: int in _navidad.get_frame_count(nombre):
			var imagen: Image = _imagen_cuadro(_navidad, nombre, cuadro)
			var etiqueta: String = "%s #%d" % [nombre, cuadro]
			assert_gt(
				_cuenta(imagen, ROJO_GORRO, REGION_CABEZA_JINETE), 3, "gorro rojo " + etiqueta
			)
			assert_gt(_cuenta(imagen, BLANCO_PELUCHE, REGION_CABEZA_JINETE), 3, "borde " + etiqueta)


func test_el_jinete_lleva_bufanda_verde_en_todos_los_cuadros() -> void:
	if _navidad == null:
		fail_test("falta caballo_navidad_frames.tres")
		return
	for nombre: StringName in MONTADAS:
		for cuadro: int in _navidad.get_frame_count(nombre):
			var imagen: Image = _imagen_cuadro(_navidad, nombre, cuadro)
			var cuenta: int = _cuenta(imagen, VERDE_BUFANDA, REGION_CUELLO_JINETE)
			assert_gt(cuenta, 5, "bufanda %s #%d" % [nombre, cuadro])


func test_el_saco_del_jinete_es_rojo_y_no_queda_camisa_azul() -> void:
	if _navidad == null:
		fail_test("falta caballo_navidad_frames.tres")
		return
	for nombre: StringName in MONTADAS:
		var imagen: Image = _imagen_cuadro(_navidad, nombre, 0)
		assert_gt(_cuenta(imagen, ROJO_GORRO, REGION_TORSO_JINETE), 15, "saco rojo " + nombre)
		assert_eq(_cuenta(imagen, CAMISA_AZUL, REGION_TODO), 0, "sin camisa azul " + nombre)
		assert_eq(_cuenta(imagen, CAMISA_AZUL_SOMBRA, REGION_TODO), 0, "sin sombra azul " + nombre)


func test_el_saco_de_frente_lleva_copos_blancos_y_franja_verde() -> void:
	if _navidad == null:
		fail_test("falta caballo_navidad_frames.tres")
		return
	var imagen: Image = _imagen_cuadro(_navidad, &"montado_quieto_abajo", 0)
	assert_gt(_cuenta(imagen, BLANCO_PELUCHE, REGION_TORSO_JINETE), 2, "copos")
	assert_gt(_cuenta(imagen, VERDE_BUFANDA, REGION_TORSO_JINETE), 4, "franja verde")


func test_la_hoja_normal_sigue_con_camisa_azul() -> void:
	var imagen: Image = _imagen_cuadro(_normal, &"montado_quieto_abajo", 0)
	assert_gt(_cuenta(imagen, CAMISA_AZUL, REGION_TODO), 20)
	assert_eq(_cuenta(imagen, ROJO_GORRO, REGION_CABEZA_JINETE), 0)
