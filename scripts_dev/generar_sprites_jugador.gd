extends SceneTree
## Genera la hoja de sprites del jugador (cuadros de 32x32) y su SpriteFrames.
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_jugador.gd
## Luego: godot --headless --path lulo-valley --import  (crea el .import del PNG)
## Hoja: una fila por animación y dirección (12 filas), una columna por cuadro (máx. 4).

const LADO: int = 32
const COLUMNAS: int = 4
const RUTA_HOJA: String = "res://assets/sprites/jugador/jugador_hoja.png"
const RUTA_FRAMES: String = "res://assets/sprites/jugador/jugador_frames.tres"
const DIRECCIONES: Array[String] = ["abajo", "arriba", "izquierda", "derecha"]
const ANIMACIONES: Dictionary = {
	"quieto": {"cuadros": 2, "fps": 2.0, "bucle": true},
	"caminar": {"cuadros": 4, "fps": 8.0, "bucle": true},
	"usar": {"cuadros": 3, "fps": 10.0, "bucle": false},
}
const TRANSPARENTE := Color(0, 0, 0, 0)
const CONTORNO := Color("2a1d12")
const PIEL := Color("f0c8a0")
const PELO := Color("5a3a22")
const CAMISA := Color("3a6fc4")
const CAMISA_SOMBRA := Color("2d559a")
const PANTALON := Color("4a3a2a")
const BOTA := Color("2a1d12")
const SOMBRERO := Color("d9b24a")
const SOMBRERO_BANDA := Color("a8402f")
const OJO := Color("1a1a1a")


func _init() -> void:
	var filas: Array[Dictionary] = _filas()
	var hoja := Image.create(COLUMNAS * LADO, filas.size() * LADO, false, Image.FORMAT_RGBA8)
	hoja.fill(TRANSPARENTE)
	for fila: int in filas.size():
		var datos: Dictionary = filas[fila]
		for cuadro: int in datos["cuadros"] as int:
			var imagen: Image = _cuadro(datos["anim"] as String, datos["dir"] as String, cuadro)
			hoja.blit_rect(imagen, Rect2i(0, 0, LADO, LADO), Vector2i(cuadro * LADO, fila * LADO))
	print("PNG: ", error_string(hoja.save_png(_ruta_hoja())))
	print("Frames: ", error_string(_guardar_frames(filas)))
	quit()


## Rutas de salida: las variantes de ropa las sobrescriben.
func _ruta_hoja() -> String:
	return RUTA_HOJA


func _ruta_frames() -> String:
	return RUTA_FRAMES


## Ganchos de vestuario (no hacen nada en la ropa normal), llamados con la pose ya dibujada.
func _vestir_frontal(_imagen: Image, _pose: Dictionary, _espalda: bool) -> void:
	pass


func _vestir_lateral(_imagen: Image, _pose: Dictionary) -> void:
	pass


func _filas() -> Array[Dictionary]:
	var filas: Array[Dictionary] = []
	for anim: String in ANIMACIONES:
		for dir: String in DIRECCIONES:
			var cuadros: int = (ANIMACIONES[anim] as Dictionary)["cuadros"] as int
			filas.append({"anim": anim, "dir": dir, "cuadros": cuadros})
	return filas


func _guardar_frames(filas: Array[Dictionary]) -> Error:
	var total: int = 2
	var subs: String = ""
	var anims: PackedStringArray = []
	for fila: int in filas.size():
		var datos: Dictionary = filas[fila]
		var cuadros: PackedStringArray = []
		for c: int in datos["cuadros"] as int:
			subs += _sub_recurso(c, fila)
			total += 1
			cuadros.append('{\n"duration": 1.0,\n"texture": SubResource("c_%d_%d")\n}' % [c, fila])
		anims.append(_texto_animacion(datos, cuadros))
	var texto: String = '[gd_resource type="SpriteFrames" load_steps=%d format=3]\n\n' % total
	texto += '[ext_resource type="Texture2D" path="%s" id="1_hoja"]\n\n' % _ruta_hoja()
	texto += subs + "[resource]\nanimations = [" + ", ".join(anims) + "]\n"
	var archivo := FileAccess.open(_ruta_frames(), FileAccess.WRITE)
	if archivo == null:
		return FileAccess.get_open_error()
	archivo.store_string(texto)
	return OK


func _sub_recurso(columna: int, fila: int) -> String:
	var cabecera: String = '[sub_resource type="AtlasTexture" id="c_%d_%d"]\n' % [columna, fila]
	var atlas: String = 'atlas = ExtResource("1_hoja")\n'
	var region: String = "region = Rect2(%d, %d, %d, %d)\n\n" % [columna * LADO, fila * LADO, LADO, LADO]
	return cabecera + atlas + region


func _texto_animacion(datos: Dictionary, cuadros: PackedStringArray) -> String:
	var config: Dictionary = ANIMACIONES[datos["anim"]] as Dictionary
	var nombre: String = "%s_%s" % [datos["anim"], datos["dir"]]
	var bucle: String = str(config["bucle"]).to_lower()
	var velocidad: String = str(config["fps"])
	return '{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}' % [", ".join(cuadros), bucle, nombre, velocidad]


func _cuadro(anim: String, dir: String, cuadro: int) -> Image:
	var imagen := Image.create(LADO, LADO, false, Image.FORMAT_RGBA8)
	imagen.fill(TRANSPARENTE)
	var pose: Dictionary = _pose(anim, cuadro)
	if dir == "derecha":
		_lateral(imagen, pose)
		imagen.flip_x()
	elif dir == "izquierda":
		_lateral(imagen, pose)
	else:
		_frontal(imagen, pose, dir == "arriba")
	_contornear(imagen)
	return imagen


## Pose: dy (respiración o rebote), fase de la pierna (0-3) y cuadro de uso (-1 sin uso).
func _pose(anim: String, cuadro: int) -> Dictionary:
	match anim:
		"quieto":
			return {"dy": cuadro, "fase": 1, "uso": -1}
		"caminar":
			return {"dy": cuadro % 2, "fase": cuadro, "uso": -1}
		_:
			return {"dy": 0, "fase": 1, "uso": cuadro}


## Cuánto se levanta cada pierna (izquierda, derecha) en cada fase del paso.
func _levanta(fase: int) -> Vector2i:
	var fases: Array[Vector2i] = [Vector2i(2, 0), Vector2i(0, 0), Vector2i(0, 2), Vector2i(0, 0)]
	return fases[fase]


func _frontal(imagen: Image, pose: Dictionary, espalda: bool) -> void:
	var dy: int = pose["dy"] as int
	var levanta: Vector2i = _levanta(pose["fase"] as int)
	var uso: int = pose["uso"] as int
	_rect(imagen, 11, 23, 5, 6 - levanta.x, PANTALON)
	_rect(imagen, 16, 23, 5, 6 - levanta.y, PANTALON)
	_rect(imagen, 10, 29 - levanta.x, 6, 2, BOTA)
	_rect(imagen, 16, 29 - levanta.y, 6, 2, BOTA)
	_rect(imagen, 10, 14 + dy, 12, 9, CAMISA)
	_rect(imagen, 10, 21 + dy, 12, 1, CAMISA_SOMBRA)
	_cabeza_frontal(imagen, dy, espalda)
	var balanceo: int = (levanta.x - levanta.y) / 2
	_rect(imagen, 7, 15 + dy + balanceo, 3, 6, CAMISA)
	_rect(imagen, 7, 21 + dy + balanceo, 3, 2, PIEL)
	if uso < 0:
		_rect(imagen, 22, 15 + dy - balanceo, 3, 6, CAMISA)
		_rect(imagen, 22, 21 + dy - balanceo, 3, 2, PIEL)
	else:
		_brazo_usando_frontal(imagen, uso, espalda)
	_vestir_frontal(imagen, pose, espalda)


func _cabeza_frontal(imagen: Image, dy: int, espalda: bool) -> void:
	_rect(imagen, 11, 8 + dy, 10, 6, PELO if espalda else PIEL)
	if not espalda:
		_rect(imagen, 13, 10 + dy, 2, 2, OJO)
		_rect(imagen, 17, 10 + dy, 2, 2, OJO)
	_rect(imagen, 9, 5 + dy, 14, 3, SOMBRERO)
	_rect(imagen, 12, 2 + dy, 8, 4, SOMBRERO)
	_rect(imagen, 12, 5 + dy, 8, 1, SOMBRERO_BANDA)


func _brazo_usando_frontal(imagen: Image, uso: int, espalda: bool) -> void:
	if espalda:
		var alto: int = [6, 9, 8][uso]
		_rect(imagen, 21, 20 - alto, 3, alto, CAMISA)
		_rect(imagen, 21, 17 - alto, 3, 3, PIEL)
		return
	var tramos: Array = [[22, 9, 3, 7, 6], [19, 16, 4, 9, 24], [19, 18, 4, 9, 26]]
	var t: Array = tramos[uso]
	_rect(imagen, t[0] as int, t[1] as int, t[2] as int, t[3] as int, CAMISA)
	_rect(imagen, t[0] as int, t[4] as int, t[2] as int, 3, PIEL)


func _lateral(imagen: Image, pose: Dictionary) -> void:
	var dy: int = pose["dy"] as int
	var pasos: Array[int] = [-3, 0, 3, 0]
	var paso: int = pasos[pose["fase"] as int]
	var uso: int = pose["uso"] as int
	_rect(imagen, 12 + paso, 23, 4, 6, PANTALON)
	_rect(imagen, 11 + paso, 29, 5, 2, BOTA)
	_rect(imagen, 17 - paso, 23, 4, 6, PANTALON)
	_rect(imagen, 16 - paso, 29, 5, 2, BOTA)
	_rect(imagen, 12, 14 + dy, 9, 9, CAMISA)
	_rect(imagen, 12, 21 + dy, 9, 1, CAMISA_SOMBRA)
	_rect(imagen, 11, 8 + dy, 10, 6, PIEL)
	_rect(imagen, 17, 8 + dy, 4, 5, PELO)
	_rect(imagen, 12, 10 + dy, 2, 2, OJO)
	_rect(imagen, 8, 5 + dy, 14, 3, SOMBRERO)
	_rect(imagen, 12, 2 + dy, 8, 4, SOMBRERO)
	_rect(imagen, 12, 5 + dy, 8, 1, SOMBRERO_BANDA)
	if uso < 0:
		_rect(imagen, 14 - paso, 15 + dy, 3, 6, CAMISA_SOMBRA)
		_rect(imagen, 14 - paso, 21 + dy, 3, 2, PIEL)
	else:
		_brazo_usando_lateral(imagen, uso)
	_vestir_lateral(imagen, pose)


func _brazo_usando_lateral(imagen: Image, uso: int) -> void:
	if uso == 0:
		_rect(imagen, 11, 11, 3, 6, CAMISA_SOMBRA)
		_rect(imagen, 11, 9, 3, 2, PIEL)
		return
	var y: int = [0, 16, 18][uso]
	_rect(imagen, 5, y, 9, 3, CAMISA_SOMBRA)
	_rect(imagen, 3, y, 2, 3, PIEL)


func _rect(imagen: Image, x: int, y: int, ancho: int, alto: int, color: Color) -> void:
	for px: int in range(maxi(x, 0), mini(x + ancho, LADO)):
		for py: int in range(maxi(y, 0), mini(y + alto, LADO)):
			imagen.set_pixel(px, py, color)


func _contornear(imagen: Image) -> void:
	var copia: Image = imagen.duplicate() as Image
	for x: int in LADO:
		for y: int in LADO:
			if copia.get_pixel(x, y).a == 0.0 and _tiene_vecino_opaco(copia, x, y):
				imagen.set_pixel(x, y, CONTORNO)


func _tiene_vecino_opaco(imagen: Image, x: int, y: int) -> bool:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var v: Vector2i = Vector2i(x, y) + d
		if v.x < 0 or v.y < 0 or v.x >= LADO or v.y >= LADO:
			continue
		if imagen.get_pixel(v.x, v.y).a > 0.0:
			return true
	return false
