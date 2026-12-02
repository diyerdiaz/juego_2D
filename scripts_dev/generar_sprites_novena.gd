extends SceneTree
## Genera el pixel art de la novena: hojas de los elfos (32x32), SpriteFrames, pesebre y estrella.
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_novena.gd
## Luego: godot --headless --path lulo-valley --import  (crea los .import de los PNG)
## Hoja de cada elfo: una fila por animación, una columna por cuadro (máx. 4).

const LADO: int = 32
const COLUMNAS: int = 4
const CARPETA: String = "res://assets/sprites/novena/"
const ANIMACIONES: Array[Dictionary] = [
	{"nombre": "quieto", "cuadros": 2, "fps": 2.0},
	{"nombre": "rezar", "cuadros": 4, "fps": 3.0},
	{"nombre": "cantar", "cuadros": 4, "fps": 5.0},
	{"nombre": "aplaudir", "cuadros": 4, "fps": 6.0},
	{"nombre": "tocar_instrumento", "cuadros": 4, "fps": 6.0},
	{"nombre": "brindar", "cuadros": 4, "fps": 3.0},
]
const TRANSPARENTE := Color(0, 0, 0, 0)
const CONTORNO := Color("2a1d12")
const OJO := Color("1a1a1a")
const BOCA := Color("7a2020")
const BLANCO := Color("f4f0e6")
const CINTURON := Color("5a3a22")
const HEBILLA := Color("e8c548")
const BOTA := Color("3a2616")
const MEJILLA := Color("e89a8a")
const MARACA := Color("c8402f")
const MARACA_PUNTO := Color("f0d060")
const PALO := Color("8a6a3a")
const BOTELLA := Color("6a3d12")
const BOTELLA_CLARA := Color("9a5e22")
const ESPUMA := Color("f4f0e6")
const CERVEZA := Color("e8a82a")

## Cada variante: ropa, sombra de la ropa, gorro, sombra del gorro, piel, pompón.
const VARIANTES: Array[Dictionary] = [
	{"ropa": "2f8f4a", "sombra": "236b37", "gorro": "c63a32", "gsombra": "9a2a25", "piel": "f0c8a0", "pompon": "f4f0e6"},
	{"ropa": "c63a32", "sombra": "9a2a25", "gorro": "2f8f4a", "gsombra": "236b37", "piel": "e0b088", "pompon": "f0d060"},
	{"ropa": "3aa05a", "sombra": "2a7a43", "gorro": "3aa05a", "gsombra": "2a7a43", "piel": "f5d3b0", "pompon": "c63a32"},
	{"ropa": "d24a3c", "sombra": "a23528", "gorro": "d24a3c", "gsombra": "a23528", "piel": "c8946a", "pompon": "f4f0e6"},
	{"ropa": "246e3c", "sombra": "1a5030", "gorro": "e0a030", "gsombra": "b57c20", "piel": "f0c8a0", "pompon": "f4f0e6"},
	{"ropa": "a82f3a", "sombra": "822430", "gorro": "2a7a5a", "gsombra": "1e5a42", "piel": "9a6a48", "pompon": "f0d060"},
]
## Filas del gorro puntiagudo: [desplazamiento x respecto al centro, ancho], de abajo hacia arriba.
const FILAS_GORRO: Array[Vector2i] = [
	Vector2i(-4, 8), Vector2i(-3, 6), Vector2i(-3, 5), Vector2i(-2, 4), Vector2i(-1, 4),
	Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 2),
]


func _init() -> void:
	for variante in VARIANTES.size():
		_guardar_elfo(variante)
	_guardar(_pesebre(), "pesebre.png")
	_guardar(_estrella(), "estrella.png")
	_guardar(_mesa_con_cervezas(), "mesa_cervezas.png")
	quit()


func _guardar(imagen: Image, nombre: String) -> void:
	print(nombre, ": ", error_string(imagen.save_png(CARPETA + nombre)))


func _guardar_elfo(variante: int) -> void:
	var hoja := Image.create(COLUMNAS * LADO, ANIMACIONES.size() * LADO, false, Image.FORMAT_RGBA8)
	hoja.fill(TRANSPARENTE)
	for fila in ANIMACIONES.size():
		for cuadro in ANIMACIONES[fila]["cuadros"] as int:
			var imagen: Image = _elfo(variante, ANIMACIONES[fila]["nombre"] as String, cuadro)
			hoja.blit_rect(imagen, Rect2i(0, 0, LADO, LADO), Vector2i(cuadro * LADO, fila * LADO))
	_guardar(hoja, "elfo_hoja_%d.png" % variante)
	var error: Error = _guardar_frames(variante)
	print("elfo_frames_%d.tres: " % variante, error_string(error))


func _guardar_frames(variante: int) -> Error:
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
	var ruta_hoja: String = CARPETA + "elfo_hoja_%d.png" % variante
	var texto: String = '[gd_resource type="SpriteFrames" load_steps=%d format=3]\n\n' % total
	texto += '[ext_resource type="Texture2D" path="%s" id="1_hoja"]\n\n' % ruta_hoja
	texto += subs + "[resource]\nanimations = [" + ", ".join(anims) + "]\n"
	var archivo := FileAccess.open(CARPETA + "elfo_frames_%d.tres" % variante, FileAccess.WRITE)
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
	var plantilla: String = '{\n"frames": [%s],\n"loop": true,\n"name": &"%s",\n"speed": %s\n}'
	return plantilla % [", ".join(cuadros), datos["nombre"], str(datos["fps"])]


# ---------------------------------------------------------------- elfo

## Pose: dx (balanceo), dy (rebote), boca abierta y estado de los brazos.
func _pose(anim: String, cuadro: int) -> Dictionary:
	var vaiven: Array[int] = [0, 1, 0, -1]
	match anim:
		"quieto":
			return {"dx": 0, "dy": cuadro, "boca": false, "brazos": "abajo"}
		"rezar":
			return {"dx": vaiven[cuadro], "dy": 0, "boca": false, "brazos": "juntas"}
		"cantar":
			return {"dx": vaiven[cuadro], "dy": cuadro % 2, "boca": cuadro % 2 == 0, "brazos": "abajo"}
		"aplaudir":
			var abierto: bool = cuadro % 2 == 0
			return {"dx": 0, "dy": 0, "boca": not abierto, "brazos": "aplauso_abierto" if abierto else "aplauso_cerrado"}
		"brindar":
			var botella: Array[int] = [1, 2, 2, 1]
			return {"dx": [0, 0, 1, 0][cuadro], "dy": 0, "boca": cuadro >= 2, "brazos": "brindis", "nivel": botella[cuadro]}
		_:
			var niveles: Array[Vector2i] = [Vector2i(2, 0), Vector2i(1, 1), Vector2i(0, 2), Vector2i(1, 1)]
			return {"dx": 0, "dy": 0, "boca": cuadro % 2 == 0, "brazos": "maracas", "niveles": niveles[cuadro]}


func _elfo(variante: int, anim: String, cuadro: int) -> Image:
	var paleta: Dictionary = VARIANTES[variante]
	var pose: Dictionary = _pose(anim, cuadro)
	var imagen := Image.create(LADO, LADO, false, Image.FORMAT_RGBA8)
	imagen.fill(TRANSPARENTE)
	var cx: int = 16 + (pose["dx"] as int)
	var dy: int = pose["dy"] as int
	_piernas(imagen, paleta)
	_cuerpo(imagen, paleta, cx, dy)
	_cabeza(imagen, paleta, cx, dy, pose["boca"] as bool)
	_gorro(imagen, paleta, cx, dy)
	_brazos(imagen, paleta, cx, dy, pose)
	_contornear(imagen)
	return imagen


func _piernas(imagen: Image, paleta: Dictionary) -> void:
	_rect(imagen, 12, 26, 3, 3, Color(paleta["sombra"] as String))
	_rect(imagen, 17, 26, 3, 3, Color(paleta["sombra"] as String))
	_rect(imagen, 11, 29, 4, 2, BOTA)
	_rect(imagen, 17, 29, 4, 2, BOTA)


func _cuerpo(imagen: Image, paleta: Dictionary, cx: int, dy: int) -> void:
	_rect(imagen, cx - 5, 20 + dy, 10, 7 - dy, Color(paleta["ropa"] as String))
	_rect(imagen, cx - 5, 26, 10, 1, Color(paleta["sombra"] as String))
	_rect(imagen, cx - 5, 20 + dy, 10, 1, BLANCO)
	_rect(imagen, cx - 5, 24, 10, 1, CINTURON)
	_rect(imagen, cx - 1, 24, 2, 1, HEBILLA)


func _cabeza(imagen: Image, paleta: Dictionary, cx: int, dy: int, boca_abierta: bool) -> void:
	var piel := Color(paleta["piel"] as String)
	_rect(imagen, cx - 4, 11 + dy, 8, 9, piel)
	_rect(imagen, cx - 5, 14 + dy, 1, 3, piel)
	_rect(imagen, cx - 6, 13 + dy, 1, 3, piel)
	_rect(imagen, cx - 7, 12 + dy, 1, 2, piel)
	_rect(imagen, cx + 4, 14 + dy, 1, 3, piel)
	_rect(imagen, cx + 5, 13 + dy, 1, 3, piel)
	_rect(imagen, cx + 6, 12 + dy, 1, 2, piel)
	_rect(imagen, cx - 3, 15 + dy, 1, 2, OJO)
	_rect(imagen, cx + 2, 15 + dy, 1, 2, OJO)
	_rect(imagen, cx - 3, 17 + dy, 1, 1, MEJILLA)
	_rect(imagen, cx + 2, 17 + dy, 1, 1, MEJILLA)
	_rect(imagen, cx - 1, 18 + dy, 2, 2 if boca_abierta else 1, BOCA)


func _gorro(imagen: Image, paleta: Dictionary, cx: int, dy: int) -> void:
	var gorro := Color(paleta["gorro"] as String)
	var sombra := Color(paleta["gsombra"] as String)
	_rect(imagen, cx - 5, 10 + dy, 10, 2, Color(paleta["pompon"] as String))
	for indice in FILAS_GORRO.size():
		var fila: Vector2i = FILAS_GORRO[indice]
		var y: int = 9 - indice + dy
		_rect(imagen, cx + fila.x, y, fila.y, 1, gorro)
		_rect(imagen, cx + fila.x + fila.y - 1, y, 1, 1, sombra)
	_rect(imagen, cx + 2, 0 + dy, 3, 3, Color(paleta["pompon"] as String))


func _brazos(imagen: Image, paleta: Dictionary, cx: int, dy: int, pose: Dictionary) -> void:
	var manga := Color(paleta["ropa"] as String)
	var piel := Color(paleta["piel"] as String)
	match pose["brazos"] as String:
		"abajo":
			_brazo_caido(imagen, cx - 7, 21 + dy, manga, piel)
			_brazo_caido(imagen, cx + 5, 21 + dy, manga, piel)
		"juntas":
			_manos_al_pecho(imagen, cx, 21 + dy, manga, piel)
		"aplauso_cerrado":
			_manos_al_pecho(imagen, cx, 19, manga, piel)
		"aplauso_abierto":
			_brazo_alzado(imagen, cx - 9, manga, piel)
			_brazo_alzado(imagen, cx + 7, manga, piel)
		"brindis":
			_brazo_caido(imagen, cx - 7, 21 + dy, manga, piel)
			_brazo_con_botella(imagen, cx + 6, pose["nivel"] as int, manga, piel)
		_:
			var niveles: Vector2i = pose["niveles"] as Vector2i
			_maraca(imagen, cx - 8, niveles.x, manga, piel)
			_maraca(imagen, cx + 6, niveles.y, manga, piel)


func _brazo_caido(imagen: Image, x: int, y: int, manga: Color, piel: Color) -> void:
	_rect(imagen, x, y, 2, 5, manga)
	_rect(imagen, x, y + 5, 2, 2, piel)


func _manos_al_pecho(imagen: Image, cx: int, y: int, manga: Color, piel: Color) -> void:
	_rect(imagen, cx - 7, y - 1, 2, 5, manga)
	_rect(imagen, cx + 5, y - 1, 2, 5, manga)
	_rect(imagen, cx - 5, y + 1, 4, 2, manga)
	_rect(imagen, cx + 1, y + 1, 4, 2, manga)
	_rect(imagen, cx - 1, y, 2, 3, piel)


func _brazo_alzado(imagen: Image, x: int, manga: Color, piel: Color) -> void:
	_rect(imagen, x + 1, 20, 2, 5, manga)
	_rect(imagen, x, 17, 3, 3, piel)


## Nivel 0 = brazo abajo, 1 = a media altura, 2 = en alto.
func _maraca(imagen: Image, x: int, nivel: int, manga: Color, piel: Color) -> void:
	var y_mano: int = [26, 18, 14][nivel]
	_rect(imagen, x + 1, y_mano + 2, 2, 24 - y_mano if nivel > 0 else 4, manga)
	_rect(imagen, x + 1, y_mano, 2, 2, piel)
	var y_cabeza: int = y_mano - 4 if nivel > 0 else y_mano + 1
	_rect(imagen, x + 2, y_mano - 2 if nivel > 0 else y_mano + 2, 1, 2, PALO)
	_rect(imagen, x, y_cabeza - (1 if nivel > 0 else 0), 4, 3, MARACA)
	_rect(imagen, x + 1, y_cabeza, 1, 1, MARACA_PUNTO)
	_rect(imagen, x + 3, y_cabeza + 1, 1, 1, MARACA_PUNTO)


## Brazo derecho en alto con una botella de cerveza; nivel 1 = a media altura, 2 = en lo alto.
func _brazo_con_botella(imagen: Image, x: int, nivel: int, manga: Color, piel: Color) -> void:
	var y_mano: int = [26, 18, 13][nivel]
	_rect(imagen, x + 1, y_mano + 2, 2, 24 - y_mano, manga)
	_rect(imagen, x + 1, y_mano, 2, 2, piel)
	_botella(imagen, x + 1, y_mano - 1)


## Botella de pie: `y_base` es la fila de su base; mide 3 de ancho y 7 de alto.
func _botella(imagen: Image, x: int, y_base: int) -> void:
	_rect(imagen, x, y_base - 5, 3, 5, BOTELLA)
	_rect(imagen, x, y_base - 5, 1, 5, BOTELLA_CLARA)
	_rect(imagen, x, y_base - 3, 3, 1, HEBILLA)
	_rect(imagen, x + 1, y_base - 7, 1, 2, BOTELLA)
	_rect(imagen, x + 1, y_base - 8, 1, 1, ESPUMA)


# ------------------------------------------------------------- pesebre

const PAJA := Color("e0b84a")
const PAJA_CLARA := Color("f0d476")
const PAJA_OSCURA := Color("b08a2e")
const MADERA := Color("8a5a32")
const MADERA_OSCURA := Color("5a3a22")
const FONDO := Color("3a2a22")
const AZUL := Color("3a62c0")
const AZUL_OSCURO := Color("2a4a96")
const TUNICA := Color("a8602f")
const PIEL_PESEBRE := Color("f0c8a0")
const BUEY := Color("7a4a2a")
const MULA := Color("8c8c94")
const NIMBO := Color("f4d860")


func _pesebre() -> Image:
	var imagen := Image.create(64, 48, false, Image.FORMAT_RGBA8)
	imagen.fill(TRANSPARENTE)
	_rect(imagen, 9, 14, 46, 27, FONDO)
	_rect(imagen, 4, 40, 56, 7, PAJA_OSCURA)
	_rect(imagen, 6, 41, 52, 2, PAJA)
	_animales(imagen)
	_cuna(imagen)
	_virgen(imagen)
	_jose(imagen)
	_estructura(imagen)
	_techo(imagen)
	_contornear(imagen)
	return imagen


func _animales(imagen: Image) -> void:
	_rect(imagen, 9, 31, 9, 9, BUEY)
	_rect(imagen, 8, 28, 5, 6, BUEY)
	_rect(imagen, 7, 26, 1, 3, BLANCO)
	_rect(imagen, 13, 26, 1, 3, BLANCO)
	_rect(imagen, 9, 30, 1, 1, OJO)
	_rect(imagen, 46, 31, 9, 9, MULA)
	_rect(imagen, 51, 27, 5, 7, MULA)
	_rect(imagen, 51, 24, 1, 3, MULA)
	_rect(imagen, 54, 24, 1, 3, MULA)
	_rect(imagen, 54, 30, 1, 1, OJO)


func _cuna(imagen: Image) -> void:
	_rect(imagen, 26, 35, 12, 5, MADERA)
	_rect(imagen, 25, 34, 14, 2, MADERA_OSCURA)
	_rect(imagen, 27, 33, 10, 2, PAJA_CLARA)
	_rect(imagen, 31, 31, 6, 3, BLANCO)
	_rect(imagen, 28, 30, 4, 4, PIEL_PESEBRE)
	_rect(imagen, 29, 32, 1, 1, OJO)
	_rect(imagen, 27, 28, 6, 1, NIMBO)
	_rect(imagen, 26, 29, 1, 2, NIMBO)
	_rect(imagen, 33, 29, 1, 2, NIMBO)


func _virgen(imagen: Image) -> void:
	_rect(imagen, 18, 25, 7, 3, AZUL)
	_rect(imagen, 17, 28, 9, 4, AZUL)
	_rect(imagen, 16, 32, 11, 8, AZUL)
	_rect(imagen, 16, 38, 11, 2, AZUL_OSCURO)
	_rect(imagen, 19, 22, 5, 5, AZUL_OSCURO)
	_rect(imagen, 20, 23, 3, 3, PIEL_PESEBRE)
	_rect(imagen, 20, 21, 3, 1, NIMBO)
	_rect(imagen, 19, 22, 1, 2, NIMBO)
	_rect(imagen, 23, 22, 1, 2, NIMBO)
	_rect(imagen, 21, 28, 3, 2, BLANCO)


func _jose(imagen: Image) -> void:
	_rect(imagen, 41, 27, 7, 4, TUNICA)
	_rect(imagen, 40, 31, 9, 9, TUNICA)
	_rect(imagen, 40, 38, 9, 2, Color("7a4421"))
	_rect(imagen, 42, 22, 5, 5, PIEL_PESEBRE)
	_rect(imagen, 42, 21, 5, 2, Color("4a3020"))
	_rect(imagen, 42, 25, 5, 2, Color("4a3020"))
	_rect(imagen, 43, 23, 1, 1, OJO)
	_rect(imagen, 45, 23, 1, 1, OJO)
	_rect(imagen, 50, 24, 1, 16, MADERA)
	_rect(imagen, 49, 23, 3, 1, MADERA)


func _estructura(imagen: Image) -> void:
	_rect(imagen, 6, 14, 3, 28, MADERA)
	_rect(imagen, 55, 14, 3, 28, MADERA)
	_rect(imagen, 6, 14, 1, 28, MADERA_OSCURA)
	_rect(imagen, 57, 14, 1, 28, MADERA_OSCURA)


func _techo(imagen: Image) -> void:
	for fila in 12:
		var mitad: int = 3 + fila * 29 / 11
		var y: int = 4 + fila
		_rect(imagen, 32 - mitad, y, mitad * 2, 1, PAJA)
		if fila % 3 == 1:
			_rect(imagen, 32 - mitad + 2, y, mitad * 2 - 4, 1, PAJA_CLARA)
		_rect(imagen, 32 + mitad - 3, y, 3, 1, PAJA_OSCURA)
	for x in range(3, 62, 3):
		_rect(imagen, x, 16, 2, 2 + (x / 3) % 2, PAJA_OSCURA)


func _estrella() -> Image:
	var filas: PackedStringArray = [
		".....Y.....",
		".....Y.....",
		"....YWY....",
		"....YWY....",
		"YYYYYWYYYYY",
		".YYWWWWWYY.",
		"..YYWWWYY..",
		"..YYWWWYY..",
		".YYY.W.YYY.",
		".YY.....YY.",
		"YY.......YY",
	]
	var imagen := Image.create(11, 11, false, Image.FORMAT_RGBA8)
	imagen.fill(TRANSPARENTE)
	for y in filas.size():
		for x in 11:
			var letra: String = filas[y][x]
			if letra == "Y":
				imagen.set_pixel(x, y, Color("f6d34a"))
			elif letra == "W":
				imagen.set_pixel(x, y, Color("fff6c8"))
	return imagen


# ------------------------------------------------------- mesa con cervezas

const MESA_ANCHO: int = 48
const MESA_ALTO: int = 32
const MESA_TAPA := Color("a8723c")
const MESA_TAPA_CLARA := Color("c28a4c")
const MESA_BORDE := Color("6a4424")


func _mesa_con_cervezas() -> Image:
	var imagen := Image.create(MESA_ANCHO, MESA_ALTO, false, Image.FORMAT_RGBA8)
	imagen.fill(TRANSPARENTE)
	_rect(imagen, 21, 20, 6, 10, MADERA_OSCURA)
	_rect(imagen, 15, 29, 18, 2, MADERA_OSCURA)
	_rect(imagen, 4, 14, 40, 8, MESA_TAPA)
	_rect(imagen, 8, 12, 32, 2, MESA_TAPA)
	_rect(imagen, 8, 22, 32, 1, MESA_BORDE)
	_rect(imagen, 4, 21, 40, 1, MESA_BORDE)
	_rect(imagen, 8, 12, 32, 1, MESA_TAPA_CLARA)
	for x: int in [10, 17, 28, 35]:
		_botella(imagen, x, 17)
	_jarra(imagen, 22, 18)
	_contornear(imagen)
	return imagen


func _jarra(imagen: Image, x: int, y_base: int) -> void:
	_rect(imagen, x, y_base - 6, 5, 6, CERVEZA)
	_rect(imagen, x, y_base - 7, 5, 2, ESPUMA)
	_rect(imagen, x + 5, y_base - 5, 2, 3, ESPUMA)
	_rect(imagen, x + 1, y_base - 4, 1, 3, Color("f6c85a"))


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
