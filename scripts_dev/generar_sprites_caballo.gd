extends SceneTree
## Genera la hoja de sprites del caballo criollo (cuadros de 64x48) y su SpriteFrames.
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_caballo.gd
## Luego: godot --headless --path lulo-valley --import  (crea el .import del PNG)
## Tamaño 64x48: la vista lateral del caballo es larga (cuerpo, cuello y cola) y con el
## jinete encima necesita unos 46 px de alto; con 48x48 la vista lateral quedaría apretada.
## Hoja: una fila por animación y dirección, una columna por cuadro (máx. 6).

const ANCHO: int = 64
const ALTO: int = 48
const COLUMNAS: int = 6
const SUELO: int = 46
const RUTA_HOJA: String = "res://assets/sprites/caballo/caballo_hoja.png"
const RUTA_FRAMES: String = "res://assets/sprites/caballo/caballo_frames.tres"
const DIRECCIONES: Array[String] = ["abajo", "arriba", "izquierda", "derecha"]
const ANIMACIONES: Dictionary = {
	"quieto": {"cuadros": 2, "fps": 2.0, "dirs": true},
	"caminar": {"cuadros": 4, "fps": 6.0, "dirs": true},
	"pastar": {"cuadros": 2, "fps": 2.0, "dirs": false},
	"montado_quieto": {"cuadros": 2, "fps": 2.0, "dirs": true},
	"montado_galope": {"cuadros": 6, "fps": 12.0, "dirs": true},
}
const REBOTE_GALOPE: Array[int] = [0, -2, -3, -2, 0, 1]
const TRANSPARENTE := Color(0, 0, 0, 0)
const CONTORNO := Color("2a1d12")
const CAFE := Color("8a5a34")
const CAFE_SOMBRA := Color("6b4326")
const CRIN := Color("2a1a12")
const HOCICO := Color("b08a64")
const MONTURA := Color("5a3a22")
const MANTA := Color("a8402f")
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
	var hoja := Image.create(COLUMNAS * ANCHO, filas.size() * ALTO, false, Image.FORMAT_RGBA8)
	hoja.fill(TRANSPARENTE)
	for fila: int in filas.size():
		var datos: Dictionary = filas[fila]
		for cuadro: int in datos["cuadros"] as int:
			var imagen: Image = _cuadro(datos["anim"] as String, datos["dir"] as String, cuadro)
			var destino := Vector2i(cuadro * ANCHO, fila * ALTO)
			hoja.blit_rect(imagen, Rect2i(0, 0, ANCHO, ALTO), destino)
	print("PNG: ", error_string(hoja.save_png(_ruta_hoja())))
	print("Frames: ", error_string(_guardar_frames(filas)))
	quit()


## Rutas de salida: las variantes de ropa del jinete las sobrescriben.
func _ruta_hoja() -> String:
	return RUTA_HOJA


func _ruta_frames() -> String:
	return RUTA_FRAMES


## Ganchos de vestuario del jinete (no hacen nada en la ropa normal), llamados con el jinete
## ya dibujado; `dy` es el rebote del cuerpo.
func _vestir_jinete_lateral(_imagen: Image, _dy: int) -> void:
	pass


func _vestir_jinete_frontal(_imagen: Image, _dy: int, _espalda: bool) -> void:
	pass


func _filas() -> Array[Dictionary]:
	var filas: Array[Dictionary] = []
	for anim: String in ANIMACIONES:
		var config: Dictionary = ANIMACIONES[anim] as Dictionary
		var dirs: Array[String] = DIRECCIONES if (config["dirs"] as bool) else ([""] as Array[String])
		for dir: String in dirs:
			filas.append({"anim": anim, "dir": dir, "cuadros": config["cuadros"]})
	return filas


func _nombre(datos: Dictionary) -> String:
	if (datos["dir"] as String).is_empty():
		return datos["anim"] as String
	return "%s_%s" % [datos["anim"], datos["dir"]]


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
	var region: String = "region = Rect2(%d, %d, %d, %d)\n\n" % [columna * ANCHO, fila * ALTO, ANCHO, ALTO]
	return cabecera + atlas + region


func _texto_animacion(datos: Dictionary, cuadros: PackedStringArray) -> String:
	var config: Dictionary = ANIMACIONES[datos["anim"]] as Dictionary
	var velocidad: String = str(config["fps"])
	var modelo: String = '{\n"frames": [%s],\n"loop": true,\n"name": &"%s",\n"speed": %s\n}'
	return modelo % [", ".join(cuadros), _nombre(datos), velocidad]


func _cuadro(anim: String, dir: String, cuadro: int) -> Image:
	var imagen := Image.create(ANCHO, ALTO, false, Image.FORMAT_RGBA8)
	imagen.fill(TRANSPARENTE)
	var pose: Dictionary = _pose(anim, cuadro)
	if dir == "derecha":
		_lateral(imagen, pose)
		imagen.flip_x()
	elif dir == "izquierda" or dir.is_empty():
		_lateral(imagen, pose)
	else:
		_frontal(imagen, pose, dir == "arriba")
	_contornear(imagen)
	return imagen


## Pose: montado, rebote del cuerpo (dy), fase de las patas (0-1), amplitud y alzada de
## las patas, cabeza baja (pastar) y desplazamiento de la cabeza al respirar o morder.
func _pose(anim: String, cuadro: int) -> Dictionary:
	var pose: Dictionary = {
		"montado": anim.begins_with("montado"), "dy": 0, "t": 0.0, "amp": 0, "alza": 0,
		"baja": anim == "pastar", "cabeza": cuadro, "galope": false,
	}
	if anim == "caminar":
		pose.merge({"t": cuadro / 4.0, "amp": 3, "alza": 2, "dy": cuadro % 2}, true)
	elif anim == "montado_galope":
		pose.merge({"t": cuadro / 6.0, "amp": 8, "alza": 6, "dy": REBOTE_GALOPE[cuadro]}, true)
		pose["galope"] = true
	return pose


## Fase de cada pata (delantera cercana, delantera lejana, trasera cercana, trasera lejana).
func _fases(pose: Dictionary) -> Array[float]:
	if pose["galope"] as bool:
		return [0.0, 0.12, 0.5, 0.62]
	return [0.0, 0.5, 0.25, 0.75]


func _lateral(imagen: Image, pose: Dictionary) -> void:
	var dy: int = pose["dy"] as int
	var fases: Array[float] = _fases(pose)
	_pata_lateral(imagen, 25, dy, fases[1], pose, CAFE_SOMBRA)
	_pata_lateral(imagen, 43, dy, fases[3], pose, CAFE_SOMBRA)
	_rect(imagen, 18, 26 + dy, 28, 10, CAFE)
	_rect(imagen, 18, 34 + dy, 28, 2, CAFE_SOMBRA)
	_cola_lateral(imagen, dy, pose)
	_cabeza_lateral(imagen, pose)
	_rect(imagen, 27, 24 + dy, 9, 3, MONTURA)
	_rect(imagen, 26, 26 + dy, 11, 3, MANTA)
	_pata_lateral(imagen, 20, dy, fases[0], pose, CAFE)
	_pata_lateral(imagen, 39, dy, fases[2], pose, CAFE)
	if pose["montado"] as bool:
		_jinete_lateral(imagen, dy)


func _pata_lateral(imagen: Image, x: int, dy: int, fase: float, pose: Dictionary, color: Color) -> void:
	var angulo: float = TAU * fase
	var desplazamiento: int = roundi(sin(angulo) * (pose["amp"] as int))
	var alzada: int = roundi(maxf(0.0, cos(angulo)) * (pose["alza"] as int))
	var cadera := Vector2i(x, 34 + dy)
	var pie := Vector2i(x + desplazamiento, SUELO - alzada)
	_trazo(imagen, cadera, pie, color)
	_rect(imagen, pie.x, pie.y - 2, 3, 2, CRIN)


func _trazo(imagen: Image, desde: Vector2i, hasta: Vector2i, color: Color) -> void:
	var tramo: int = maxi(hasta.y - 2 - desde.y, 1)
	for paso: int in range(tramo + 1):
		var x: int = roundi(lerpf(desde.x, hasta.x, float(paso) / tramo))
		_rect(imagen, x, desde.y + paso, 3, 1, color)


func _cola_lateral(imagen: Image, dy: int, pose: Dictionary) -> void:
	var vaiven: int = 1 if (pose["cabeza"] as int) % 2 == 1 else 0
	var largo: int = 6 if (pose["galope"] as bool) else 9
	_rect(imagen, 45, 27 + dy, 3, 3, CRIN)
	_rect(imagen, 47 + vaiven, 30 + dy, 3, largo, CRIN)


func _cabeza_lateral(imagen: Image, pose: Dictionary) -> void:
	var dy: int = pose["dy"] as int
	if pose["baja"] as bool:
		var mordisco: int = pose["cabeza"] as int
		_rect(imagen, 12, 22 + dy, 9, 14, CAFE)
		_rect(imagen, 19, 21 + dy, 2, 14, CRIN)
		_rect(imagen, 5, 35 + mordisco, 10, 6, CAFE)
		_rect(imagen, 3, 38 + mordisco, 4, 4, HOCICO)
		_rect(imagen, 10, 36 + mordisco, 2, 2, OJO)
		_rect(imagen, 11, 33 + mordisco, 2, 3, CAFE_SOMBRA)
		return
	var cabeza: int = 0 if (pose["galope"] as bool) else (pose["cabeza"] as int) % 2
	_rect(imagen, 13, 16 + dy, 8, 14, CAFE)
	_rect(imagen, 19, 15 + dy, 3, 14, CRIN)
	_rect(imagen, 13, 14 + dy, 3, 3, CRIN)
	_rect(imagen, 5, 18 + dy + cabeza, 10, 6, CAFE)
	_rect(imagen, 3, 21 + dy + cabeza, 4, 4, HOCICO)
	_rect(imagen, 9, 19 + dy + cabeza, 2, 2, OJO)
	_rect(imagen, 12, 13 + dy + cabeza, 2, 4, CAFE_SOMBRA)


func _jinete_lateral(imagen: Image, dy: int) -> void:
	_rect(imagen, 28, 26 + dy, 5, 8, PANTALON)
	_rect(imagen, 28, 33 + dy, 5, 3, BOTA)
	_rect(imagen, 27, 15 + dy, 8, 11, CAMISA)
	_rect(imagen, 27, 24 + dy, 8, 1, CAMISA_SOMBRA)
	_rect(imagen, 30, 17 + dy, 3, 7, CAMISA_SOMBRA)
	_rect(imagen, 30, 23 + dy, 3, 2, PIEL)
	_rect(imagen, 26, 8 + dy, 9, 7, PIEL)
	_rect(imagen, 31, 8 + dy, 4, 5, PELO)
	_rect(imagen, 27, 10 + dy, 2, 2, OJO)
	_rect(imagen, 24, 7 + dy, 13, 2, SOMBRERO)
	_rect(imagen, 27, 3 + dy, 7, 5, SOMBRERO)
	_rect(imagen, 27, 7 + dy, 7, 1, SOMBRERO_BANDA)
	_vestir_jinete_lateral(imagen, dy)


func _frontal(imagen: Image, pose: Dictionary, espalda: bool) -> void:
	var dy: int = pose["dy"] as int
	var montado: bool = pose["montado"] as bool
	var angulo: float = TAU * (pose["t"] as float)
	var izq: int = roundi(maxf(0.0, sin(angulo)) * (pose["alza"] as int))
	var der: int = roundi(maxf(0.0, -sin(angulo)) * (pose["alza"] as int))
	_rect(imagen, 25, 36 + dy, 4, SUELO - 36 - dy - izq, CAFE)
	_rect(imagen, 25, SUELO - izq - 2, 4, 2, CRIN)
	_rect(imagen, 35, 36 + dy, 4, SUELO - 36 - dy - der, CAFE)
	_rect(imagen, 35, SUELO - der - 2, 4, 2, CRIN)
	_rect(imagen, 23, 26 + dy, 18, 12, CAFE)
	_rect(imagen, 23, 36 + dy, 18, 2, CAFE_SOMBRA)
	_rect(imagen, 22, 29 + dy, 20, 3, MANTA)
	if espalda:
		var vaiven: int = 1 if (pose["cabeza"] as int) % 2 == 1 else 0
		_rect(imagen, 30 + vaiven, 28 + dy, 4, 12, CRIN)
		_rect(imagen, 27, 14 + dy, 10, 12, CAFE)
	else:
		_cabeza_frontal(imagen, dy)
	if montado:
		_jinete_frontal(imagen, dy, espalda)


func _cabeza_frontal(imagen: Image, dy: int) -> void:
	_rect(imagen, 28, 16 + dy, 8, 12, CAFE)
	_rect(imagen, 27, 20 + dy, 10, 12, CAFE)
	_rect(imagen, 29, 28 + dy, 6, 4, HOCICO)
	_rect(imagen, 29, 30 + dy, 1, 1, CRIN)
	_rect(imagen, 34, 30 + dy, 1, 1, CRIN)
	_rect(imagen, 28, 22 + dy, 2, 2, OJO)
	_rect(imagen, 34, 22 + dy, 2, 2, OJO)
	_rect(imagen, 27, 15 + dy, 2, 4, CAFE_SOMBRA)
	_rect(imagen, 35, 15 + dy, 2, 4, CAFE_SOMBRA)
	_rect(imagen, 29, 17 + dy, 6, 3, CRIN)
	_rect(imagen, 26, 20 + dy, 1, 8, CRIN)
	_rect(imagen, 37, 20 + dy, 1, 8, CRIN)


func _jinete_frontal(imagen: Image, dy: int, espalda: bool) -> void:
	_rect(imagen, 21, 24 + dy, 4, 10, PANTALON)
	_rect(imagen, 39, 24 + dy, 4, 10, PANTALON)
	_rect(imagen, 21, 33 + dy, 4, 3, BOTA)
	_rect(imagen, 39, 33 + dy, 4, 3, BOTA)
	_rect(imagen, 25, 10 + dy, 14, 14, CAMISA)
	_rect(imagen, 25, 22 + dy, 14, 1, CAMISA_SOMBRA)
	_rect(imagen, 22, 11 + dy, 3, 9, CAMISA)
	_rect(imagen, 39, 11 + dy, 3, 9, CAMISA)
	_rect(imagen, 22, 19 + dy, 3, 2, PIEL)
	_rect(imagen, 39, 19 + dy, 3, 2, PIEL)
	_rect(imagen, 27, 4 + dy, 10, 7, PELO if espalda else PIEL)
	if not espalda:
		_rect(imagen, 29, 6 + dy, 2, 2, OJO)
		_rect(imagen, 33, 6 + dy, 2, 2, OJO)
	_rect(imagen, 25, 3 + dy, 14, 2, SOMBRERO)
	_rect(imagen, 28, 0 + dy, 8, 4, SOMBRERO)
	_rect(imagen, 28, 3 + dy, 8, 1, SOMBRERO_BANDA)
	_vestir_jinete_frontal(imagen, dy, espalda)


func _rect(imagen: Image, x: int, y: int, ancho: int, alto: int, color: Color) -> void:
	for px: int in range(maxi(x, 0), mini(x + ancho, ANCHO)):
		for py: int in range(maxi(y, 0), mini(y + alto, ALTO)):
			imagen.set_pixel(px, py, color)


func _contornear(imagen: Image) -> void:
	var copia: Image = imagen.duplicate() as Image
	for x: int in ANCHO:
		for y: int in ALTO:
			if copia.get_pixel(x, y).a == 0.0 and _tiene_vecino_opaco(copia, x, y):
				imagen.set_pixel(x, y, CONTORNO)


func _tiene_vecino_opaco(imagen: Image, x: int, y: int) -> bool:
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var v: Vector2i = Vector2i(x, y) + d
		if v.x < 0 or v.y < 0 or v.x >= ANCHO or v.y >= ALTO:
			continue
		if imagen.get_pixel(v.x, v.y).a > 0.0:
			return true
	return false
