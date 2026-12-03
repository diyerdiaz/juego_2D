extends SceneTree
## Genera el pixel art de José (túnica marrón, bastón) y María (manto azul) en
## res://assets/sprites/jose_maria/: una hoja de 32x32 por personaje y su SpriteFrames.
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_jose_maria.gd
## Luego: godot --headless --path lulo-valley --import  (crea los .import de los PNG)
## Hoja: una fila por animación, una columna por cuadro (máx. 4).

const LADO: int = 32
const COLUMNAS: int = 4
const CARPETA: String = "res://assets/sprites/jose_maria/"
const ANIMACIONES: Array[Dictionary] = [
	{"nombre": "caminar", "cuadros": 4, "fps": 6.0},
	{"nombre": "quieto", "cuadros": 2, "fps": 2.0},
	{"nombre": "asustado", "cuadros": 2, "fps": 6.0},
	{"nombre": "cantar", "cuadros": 4, "fps": 5.0},
]
const TRANSPARENTE := Color(0, 0, 0, 0)
const CONTORNO := Color("2a1d12")
const PIEL := Color("f0c8a0")
const OJO := Color("1a1a1a")
const BOCA := Color("7a2020")
const PALO := Color("8a6a3a")
const PALO_CLARO := Color("b08a4a")
const SANDALIA := Color("3a2616")
const PELO_JOSE := Color("4a2e1a")
const TUNICA := Color("a8602f")
const TUNICA_CLARA := Color("c47c42")
const CINTURON := Color("e0c070")
const MANTO := Color("3a62c0")
const MANTO_CLARO := Color("5a82e0")
const MANTO_OSCURO := Color("2a4a96")
const VELO := Color("f4f0e6")
const NIMBO := Color("f4d860")


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(CARPETA)
	for personaje: String in ["jose", "maria"]:
		_guardar_personaje(personaje)
	quit()


func _guardar_personaje(personaje: String) -> void:
	var hoja := Image.create(COLUMNAS * LADO, ANIMACIONES.size() * LADO, false, Image.FORMAT_RGBA8)
	hoja.fill(TRANSPARENTE)
	for fila in ANIMACIONES.size():
		for cuadro in ANIMACIONES[fila]["cuadros"] as int:
			var imagen: Image = _cuadro(personaje, ANIMACIONES[fila]["nombre"] as String, cuadro)
			hoja.blit_rect(imagen, Rect2i(0, 0, LADO, LADO), Vector2i(cuadro * LADO, fila * LADO))
	var error_png: Error = hoja.save_png(CARPETA + "%s_hoja.png" % personaje)
	print("%s_hoja.png: " % personaje, error_string(error_png))
	print("%s_frames.tres: " % personaje, error_string(_guardar_frames(personaje)))


func _guardar_frames(personaje: String) -> Error:
	var subs: String = ""
	var anims: PackedStringArray = []
	var total: int = 2
	for fila in ANIMACIONES.size():
		var cuadros: PackedStringArray = []
		for c in ANIMACIONES[fila]["cuadros"] as int:
			subs += _sub_recurso(c, fila)
			total += 1
			cuadros.append('{\n"duration": 1.0,\n"texture": SubResource("c_%d_%d")\n}' % [c, fila])
		anims.append(_texto_animacion(ANIMACIONES[fila], cuadros))
	var ruta_hoja: String = CARPETA + "%s_hoja.png" % personaje
	var texto: String = '[gd_resource type="SpriteFrames" load_steps=%d format=3]\n\n' % total
	texto += '[ext_resource type="Texture2D" path="%s" id="1_hoja"]\n\n' % ruta_hoja
	texto += subs + "[resource]\nanimations = [" + ", ".join(anims) + "]\n"
	var archivo := FileAccess.open(CARPETA + "%s_frames.tres" % personaje, FileAccess.WRITE)
	if archivo == null:
		return FileAccess.get_open_error()
	archivo.store_string(texto)
	return OK


func _sub_recurso(columna: int, fila: int) -> String:
	var cabecera: String = '[sub_resource type="AtlasTexture" id="c_%d_%d"]\n' % [columna, fila]
	var atlas: String = 'atlas = ExtResource("1_hoja")\n'
	var region: String = (
		"region = Rect2(%d, %d, %d, %d)\n\n" % [columna * LADO, fila * LADO, LADO, LADO]
	)
	return cabecera + atlas + region


func _texto_animacion(datos: Dictionary, cuadros: PackedStringArray) -> String:
	var plantilla: String = '{\n"frames": [%s],\n"loop": true,\n"name": &"%s",\n"speed": %s\n}'
	return plantilla % [", ".join(cuadros), datos["nombre"], str(datos["fps"])]


# ---------------------------------------------------------------- poses

## Pose: dx (balanceo), dy (rebote), paso (0/1 pie adelantado), boca abierta y brazos.
func _pose(anim: String, cuadro: int) -> Dictionary:
	var vaiven: Array[int] = [0, 1, 0, -1]
	match anim:
		"caminar":
			return {"dx": 0, "dy": [0, -1, 0, -1][cuadro], "paso": cuadro % 2 + 1, "boca": false, "brazos": "abajo"}
		"asustado":
			return {"dx": [-1, 1][cuadro], "dy": 0, "paso": 0, "boca": true, "brazos": "arriba"}
		"cantar":
			return {"dx": vaiven[cuadro], "dy": cuadro % 2, "paso": 0, "boca": cuadro % 2 == 0, "brazos": "pecho"}
		_:
			return {"dx": 0, "dy": cuadro, "paso": 0, "boca": false, "brazos": "abajo"}


func _cuadro(personaje: String, anim: String, cuadro: int) -> Image:
	var imagen := Image.create(LADO, LADO, false, Image.FORMAT_RGBA8)
	imagen.fill(TRANSPARENTE)
	var pose: Dictionary = _pose(anim, cuadro)
	if personaje == "jose":
		_dibujar_jose(imagen, pose)
	else:
		_dibujar_maria(imagen, pose)
	_contornear(imagen)
	return imagen


func _dibujar_jose(imagen: Image, pose: Dictionary) -> void:
	var cx: int = 16 + (pose["dx"] as int)
	var dy: int = pose["dy"] as int
	_baston(imagen, cx + 8, dy, pose["brazos"] as String)
	_pies(imagen, cx, pose["paso"] as int, SANDALIA, 3)
	_rect(imagen, cx - 5, 17 + dy, 10, 10, TUNICA)
	_rect(imagen, cx - 5, 17 + dy, 2, 10, TUNICA_CLARA)
	_rect(imagen, cx - 5, 22 + dy, 10, 1, CINTURON)
	_brazos(imagen, cx, dy, pose["brazos"] as String, TUNICA)
	_cabeza(imagen, cx, dy, pose["boca"] as bool)
	_rect(imagen, cx - 4, 8 + dy, 8, 3, PELO_JOSE)
	_rect(imagen, cx - 4, 11 + dy, 1, 4, PELO_JOSE)
	_rect(imagen, cx + 3, 11 + dy, 1, 4, PELO_JOSE)
	_rect(imagen, cx - 3, 14 + dy, 6, 2, PELO_JOSE)


func _dibujar_maria(imagen: Image, pose: Dictionary) -> void:
	var cx: int = 16 + (pose["dx"] as int)
	var dy: int = pose["dy"] as int
	_pies(imagen, cx, pose["paso"] as int, SANDALIA, 3)
	_rect(imagen, cx - 6, 20 + dy, 12, 8, MANTO)
	_rect(imagen, cx - 5, 17 + dy, 10, 4, MANTO)
	_rect(imagen, cx - 6, 20 + dy, 2, 8, MANTO_CLARO)
	_rect(imagen, cx + 4, 20 + dy, 2, 8, MANTO_OSCURO)
	_rect(imagen, cx - 5, 27 + dy, 10, 1, MANTO_OSCURO)
	_brazos(imagen, cx, dy, pose["brazos"] as String, MANTO)
	_cabeza(imagen, cx, dy, pose["boca"] as bool)
	_rect(imagen, cx - 5, 7 + dy, 10, 4, MANTO)
	_rect(imagen, cx - 5, 11 + dy, 2, 6, MANTO)
	_rect(imagen, cx + 3, 11 + dy, 2, 6, MANTO)
	_rect(imagen, cx - 3, 10 + dy, 6, 1, VELO)
	_rect(imagen, cx - 2, 5 + dy, 4, 1, NIMBO)


func _cabeza(imagen: Image, cx: int, dy: int, boca_abierta: bool) -> void:
	_rect(imagen, cx - 4, 9 + dy, 8, 7, PIEL)
	_rect(imagen, cx - 2, 12 + dy, 1, 1, OJO)
	_rect(imagen, cx + 1, 12 + dy, 1, 1, OJO)
	if boca_abierta:
		_rect(imagen, cx - 1, 14 + dy, 2, 2, BOCA)


func _pies(imagen: Image, cx: int, paso: int, color: Color, alto: int) -> void:
	var izquierdo: int = 28 - (1 if paso == 1 else 0)
	var derecho: int = 28 - (1 if paso == 2 else 0)
	_rect(imagen, cx - 4, izquierdo, 3, alto - 1, color)
	_rect(imagen, cx + 1, derecho, 3, alto - 1, color)


func _brazos(imagen: Image, cx: int, dy: int, postura: String, manga: Color) -> void:
	match postura:
		"arriba":
			_rect(imagen, cx - 8, 10 + dy, 2, 8, manga)
			_rect(imagen, cx + 6, 10 + dy, 2, 8, manga)
			_rect(imagen, cx - 8, 8 + dy, 2, 2, PIEL)
			_rect(imagen, cx + 6, 8 + dy, 2, 2, PIEL)
		"pecho":
			_rect(imagen, cx - 5, 18 + dy, 10, 3, manga)
			_rect(imagen, cx - 2, 18 + dy, 4, 2, PIEL)
		_:
			_rect(imagen, cx - 7, 18 + dy, 2, 7, manga)
			_rect(imagen, cx + 5, 18 + dy, 2, 7, manga)
			_rect(imagen, cx - 7, 25 + dy, 2, 2, PIEL)
			_rect(imagen, cx + 5, 25 + dy, 2, 2, PIEL)


func _baston(imagen: Image, x: int, dy: int, postura: String) -> void:
	var alto: int = 24 if postura != "arriba" else 20
	_rect(imagen, x, 29 - alto, 2, alto, PALO)
	_rect(imagen, x, 29 - alto, 1, alto, PALO_CLARO)
	_rect(imagen, x - 1, 29 - alto, 4, 2, PALO)
	_rect(imagen, x, 22 + dy, 2, 2, PIEL)


# ------------------------------------------------------------- utilidades

func _rect(imagen: Image, x: int, y: int, ancho: int, alto: int, color: Color) -> void:
	for px in range(maxi(x, 0), mini(x + ancho, imagen.get_width())):
		for py in range(maxi(y, 0), mini(y + alto, imagen.get_height())):
			imagen.set_pixel(px, py, color)


func _contornear(imagen: Image) -> void:
	var copia: Image = imagen.duplicate() as Image
	for x in imagen.get_width():
		for y in imagen.get_height():
			if copia.get_pixel(x, y).a == 0.0 and _tiene_vecino_opaco(copia, x, y):
				imagen.set_pixel(x, y, CONTORNO)


func _tiene_vecino_opaco(imagen: Image, x: int, y: int) -> bool:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var v: Vector2i = Vector2i(x, y) + d
		if v.x < 0 or v.y < 0 or v.x >= imagen.get_width() or v.y >= imagen.get_height():
			continue
		if imagen.get_pixel(v.x, v.y).a > 0.0:
			return true
	return false
