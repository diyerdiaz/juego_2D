extends GutTest

const RUTA_NORMAL: String = "res://assets/sprites/jugador/jugador_frames.tres"
const RUTA_NAVIDAD: String = "res://assets/sprites/jugador/jugador_navidad_frames.tres"
const ROJO_GORRO := Color("c8281e")
const BLANCO_PELUCHE := Color("f4f4f4")
const VERDE_BUFANDA := Color("2f8f4e")
const CAMISA_AZUL := Color("3a6fc4")
const REGION_GORRO: Rect2i = Rect2i(8, 0, 18, 8)
const REGION_GORRO_ALTO: Rect2i = Rect2i(8, 0, 18, 4)
const REGION_BUFANDA: Rect2i = Rect2i(8, 12, 18, 4)
const REGION_TORSO: Rect2i = Rect2i(8, 14, 16, 10)
const REGION_TODO: Rect2i = Rect2i(0, 0, 32, 32)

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


func test_la_hoja_navidena_existe_y_es_otra_textura() -> void:
	assert_not_null(_navidad, "falta jugador_navidad_frames.tres")
	if _navidad == null:
		return
	var atlas := _navidad.get_frame_texture(&"quieto_abajo", 0) as AtlasTexture
	var atlas_normal := _normal.get_frame_texture(&"quieto_abajo", 0) as AtlasTexture
	assert_ne(atlas.atlas.resource_path, atlas_normal.atlas.resource_path)


func test_tiene_las_mismas_animaciones_cuadros_velocidad_y_bucle() -> void:
	if _navidad == null:
		fail_test("falta jugador_navidad_frames.tres")
		return
	var nombres: PackedStringArray = _normal.get_animation_names()
	assert_eq(_navidad.get_animation_names().size(), nombres.size())
	for nombre: StringName in nombres:
		assert_true(_navidad.has_animation(nombre), str(nombre))
		assert_eq(_navidad.get_frame_count(nombre), _normal.get_frame_count(nombre), str(nombre))
		assert_eq(_navidad.get_animation_speed(nombre), _normal.get_animation_speed(nombre))
		assert_eq(_navidad.get_animation_loop(nombre), _normal.get_animation_loop(nombre))


func test_gorro_rojo_con_borde_y_pompon_blancos_en_todos_los_cuadros() -> void:
	if _navidad == null:
		fail_test("falta jugador_navidad_frames.tres")
		return
	for nombre: StringName in _normal.get_animation_names():
		for cuadro: int in _navidad.get_frame_count(nombre):
			var imagen: Image = _imagen_cuadro(_navidad, nombre, cuadro)
			var etiqueta: String = "%s #%d" % [nombre, cuadro]
			assert_gt(_cuenta(imagen, ROJO_GORRO, REGION_GORRO), 10, "gorro rojo " + etiqueta)
			assert_gt(_cuenta(imagen, BLANCO_PELUCHE, REGION_GORRO), 10, "borde " + etiqueta)


func test_bufanda_verde_en_todos_los_cuadros() -> void:
	if _navidad == null:
		fail_test("falta jugador_navidad_frames.tres")
		return
	for nombre: StringName in _normal.get_animation_names():
		for cuadro: int in _navidad.get_frame_count(nombre):
			var imagen: Image = _imagen_cuadro(_navidad, nombre, cuadro)
			var cuenta: int = _cuenta(imagen, VERDE_BUFANDA, REGION_BUFANDA)
			assert_gt(cuenta, 5, "bufanda %s #%d" % [nombre, cuadro])


func test_el_saco_es_rojo_y_no_queda_camisa_azul() -> void:
	if _navidad == null:
		fail_test("falta jugador_navidad_frames.tres")
		return
	for nombre: StringName in [&"quieto_abajo", &"caminar_derecha", &"usar_arriba"]:
		var imagen: Image = _imagen_cuadro(_navidad, nombre, 0)
		assert_gt(_cuenta(imagen, ROJO_GORRO, REGION_TORSO), 20, "saco rojo " + nombre)
		assert_eq(_cuenta(imagen, CAMISA_AZUL, REGION_TODO), 0, "sin camisa azul " + nombre)


func test_el_saco_de_frente_lleva_detalle_verde_y_copos_blancos() -> void:
	if _navidad == null:
		fail_test("falta jugador_navidad_frames.tres")
		return
	var imagen: Image = _imagen_cuadro(_navidad, &"quieto_abajo", 0)
	var torso_bajo := Rect2i(10, 16, 12, 8)
	assert_gt(_cuenta(imagen, BLANCO_PELUCHE, torso_bajo), 2, "copos")
	assert_gt(_cuenta(imagen, VERDE_BUFANDA, torso_bajo), 4, "franja verde")


func test_el_gorro_sube_y_baja_con_la_cabeza_al_respirar() -> void:
	if _navidad == null:
		fail_test("falta jugador_navidad_frames.tres")
		return
	var a: Image = _imagen_cuadro(_navidad, &"quieto_abajo", 0)
	var b: Image = _imagen_cuadro(_navidad, &"quieto_abajo", 1)
	assert_ne(_cuenta(a, ROJO_GORRO, REGION_GORRO_ALTO), _cuenta(b, ROJO_GORRO, REGION_GORRO_ALTO))
