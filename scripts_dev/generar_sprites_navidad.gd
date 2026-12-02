extends SceneTree
## Genera el arte navideño propio (pixel art) en res://assets/sprites/navidad/.
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_navidad.gd
## Luego: godot --headless --path lulo-valley --import  (crea los .import)
## Las capas de luces son hojas de 4 cuadros: la bombilla i toma el color (i + cuadro) % 4,
## así los colores se desplazan a lo largo de la guirnalda al reproducir la animación.

const CARPETA: String = "res://assets/sprites/navidad/"
const T := Color(0, 0, 0, 0)
const CUADROS_LUCES: int = 4
const FPS_LUCES: float = 2.0
const FPS_MUNECO: float = 3.0
const CUADROS_MUNECO: int = 3
const LADO_CASA: int = 96
const ANCHO_ARBOL: int = 48
const ALTO_ARBOL: int = 80
const ANCHO_MUNECO: int = 32
const ALTO_MUNECO: int = 48
const COLORES_LUCES: Array[Color] = [
	Color("e8392f"), Color("3fc24a"), Color("f5d33a"), Color("3a8bf0")
]
const CABLE := Color("1f4d2a")
const NIEVE := Color("f4f8ff")
const NIEVE_SOMBRA := Color("c5d8ee")
const CONTORNO := Color("1d2a24")
const CORONA_VERDE := Color("2f8a3a")
const CORONA_CLARA := Color("4fb04f")
const ROJO := Color("d63a30")
const ROJO_SOMBRA := Color("a82a24")
const ORO := Color("f5c63a")
const ABETO := Color("2f7a3c")
const ABETO_CLARO := Color("43a050")
const ABETO_OSCURO := Color("1f5a2b")
const TRONCO := Color("6b4423")
const TRONCO_OSCURO := Color("4d301a")
const NEGRO := Color("22222a")
const NARANJA := Color("f08a1c")
const PIEL := Color("f0c8a0")
const PIEL_SOMBRA := Color("d9a67c")
const MEJILLA := Color("d97a6a")
const MADERA := Color("7a5025")
const NIEVE_MEDIA := Color("e6eff9")
const NIEVE_AZULADA := Color("d3e3f4")
const NIEVE_SOMBRA_PROFUNDA := Color("b4cbe6")
const BROTE_CLARO := Color("6cb04f")
const BROTE_OSCURO := Color("3f8a38")
const CARPETA_BASE: String = "res://assets/sprites/"
const LADO_BALDOSA: int = 32
const SEMILLA_NIEVE: int = 2412
const PROBABILIDAD_NIEVE_MEDIA: float = 0.25
const PROBABILIDAD_NIEVE_AZULADA: float = 0.18
const MANCHAS_DE_SOMBRA: int = 7
const BROTES_DE_PASTO: int = 22
const COPOS_EN_SENDERO: int = 70
const PROFUNDIDAD_BORDE_MINIMA: int = 3
const PROFUNDIDAD_BORDE_EXTRA: int = 3
const CAPAS_DE_NIEVE_EN_COPA: int = 3
const PROBABILIDAD_CAPA_EXTRA_COPA: float = 0.5
const BOLAS_ARBOL: Array = [
	[14, 24, 0], [30, 22, 2], [22, 38, 1], [34, 44, 3], [12, 50, 2], [26, 56, 0], [38, 62, 1],
	[10, 64, 3], [20, 66, 2]
]
const LUCES_ARBOL: Array = [
	[20, 16], [27, 28], [17, 33], [33, 36], [24, 47], [16, 44], [32, 53], [18, 57], [29, 65],
	[7, 67], [42, 66], [24, 24]
]


func _init() -> void:
	_guardar(_casa_decoracion(), "casa_decoracion.png")
	_guardar(_hoja_luces(_casa_luces_cuadro, LADO_CASA, LADO_CASA), "casa_luces.png")
	_guardar(_arbol(), "arbol_navidad.png")
	_guardar(_hoja_luces(_arbol_luces_cuadro, ANCHO_ARBOL, ALTO_ARBOL), "arbol_luces.png")
	_guardar(_hoja_muneco(), "muneco_hoja.png")
	_guardar(_bola(), "bola_navidad.png")
	_guardar(_hilo_viento(), "hilo_viento.png")
	_guardar(_pasto_nevado(), "pasto_nevado.png")
	_guardar(_sendero_nevado(), "sendero_nevado.png")
	_guardar(_borde_nieve_sendero(), "sendero_borde_nieve.png")
	for nombre: String in ["arbol", "arbol_2", "arbusto"]:
		_guardar(_copa_nevada(nombre), nombre + "_nevado.png")
	var luces: Array = [["luces", 0, CUADROS_LUCES, FPS_LUCES]]
	_frames("casa_luces.png", "casa_luces", LADO_CASA, LADO_CASA, luces)
	_frames("arbol_luces.png", "arbol_luces", ANCHO_ARBOL, ALTO_ARBOL, luces)
	var munecos: Array = [
		["nieve", 0, CUADROS_MUNECO, FPS_MUNECO], ["papa_noel", 1, CUADROS_MUNECO, FPS_MUNECO]
	]
	_frames("muneco_hoja.png", "muneco", ANCHO_MUNECO, ALTO_MUNECO, munecos)
	quit()


func _guardar(imagen: Image, nombre: String) -> void:
	print(nombre, ": ", error_string(imagen.save_png(CARPETA + nombre)))


func _nueva(ancho: int, alto: int) -> Image:
	var imagen := Image.create(ancho, alto, false, Image.FORMAT_RGBA8)
	imagen.fill(T)
	return imagen


func _p(imagen: Image, x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < imagen.get_width() and y < imagen.get_height():
		imagen.set_pixel(x, y, color)


func _rect(imagen: Image, x: int, y: int, ancho: int, alto: int, color: Color) -> void:
	for j: int in alto:
		for i: int in ancho:
			_p(imagen, x + i, y + j, color)


func _disco(imagen: Image, cx: int, cy: int, radio: float, color: Color) -> void:
	var r: int = ceili(radio)
	for j: int in range(-r, r + 1):
		for i: int in range(-r, r + 1):
			if Vector2(i, j).length() <= radio:
				_p(imagen, cx + i, cy + j, color)


func _bombilla(imagen: Image, x: int, y: int, color: Color) -> void:
	_rect(imagen, x, y, 2, 2, color)
	_p(imagen, x, y, color.lightened(0.5))


func _contornear(imagen: Image) -> void:
	var copia: Image = imagen.duplicate() as Image
	var vecinos: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
	for y: int in imagen.get_height():
		for x: int in imagen.get_width():
			if copia.get_pixel(x, y).a > 0.0:
				continue
			for d: Vector2i in vecinos:
				var vx: int = x + d.x
				var vy: int = y + d.y
				if vx < 0 or vy < 0 or vx >= copia.get_width() or vy >= copia.get_height():
					continue
				if copia.get_pixel(vx, vy).a > 0.0:
					imagen.set_pixel(x, y, CONTORNO)
					break


func _hoja_luces(dibujar: Callable, ancho: int, alto: int) -> Image:
	var hoja := _nueva(ancho * CUADROS_LUCES, alto)
	for cuadro: int in CUADROS_LUCES:
		var imagen: Image = dibujar.call(cuadro) as Image
		hoja.blit_rect(imagen, Rect2i(0, 0, ancho, alto), Vector2i(cuadro * ancho, 0))
	return hoja


# --- Casa -----------------------------------------------------------------------------


func _puntos_guirnalda() -> Array[Vector2i]:
	var puntos: Array[Vector2i] = []
	for x: int in range(5, 92, 6):
		var caida: int = int(3.0 * sin(PI * float((x - 5) % 24) / 24.0))
		puntos.append(Vector2i(x, 36 + caida))
	return puntos


func _casa_decoracion() -> Image:
	var imagen := _nueva(LADO_CASA, LADO_CASA)
	_nieve_del_techo(imagen)
	for punto: Vector2i in _puntos_guirnalda():
		_rect(imagen, punto.x, punto.y, 6, 1, CABLE)
	_corona(imagen, 48, 65)
	return imagen


func _nieve_del_techo(imagen: Image) -> void:
	for x: int in LADO_CASA:
		var alto: int = 4 + (x * 7) % 3 + (2 if x % 11 < 4 else 0)
		_rect(imagen, x, 0, 1, alto, NIEVE)
		_p(imagen, x, alto, NIEVE_SOMBRA)
	for parche: Vector2i in [Vector2i(10, 14), Vector2i(60, 18), Vector2i(82, 12), Vector2i(34, 22)]:
		_rect(imagen, parche.x, parche.y, 6, 2, NIEVE)
		_rect(imagen, parche.x + 1, parche.y + 2, 4, 1, NIEVE_SOMBRA)


func _corona(imagen: Image, cx: int, cy: int) -> void:
	_disco(imagen, cx, cy, 7.0, CORONA_VERDE)
	_disco(imagen, cx, cy, 3.5, T)
	for ang: int in range(0, 360, 45):
		var v := Vector2.from_angle(deg_to_rad(float(ang))) * 5.5
		_p(imagen, cx + roundi(v.x), cy + roundi(v.y), CORONA_CLARA)
	for baya: Vector2i in [Vector2i(-5, 1), Vector2i(4, -3), Vector2i(2, 5)]:
		_rect(imagen, cx + baya.x, cy + baya.y, 2, 2, ROJO)
	_rect(imagen, cx - 3, cy + 5, 3, 3, ROJO)
	_rect(imagen, cx + 1, cy + 5, 3, 3, ROJO)
	_rect(imagen, cx - 1, cy + 6, 2, 2, ORO)


func _casa_luces_cuadro(cuadro: int) -> Image:
	var imagen := _nueva(LADO_CASA, LADO_CASA)
	var puntos: Array[Vector2i] = _puntos_guirnalda()
	for i: int in puntos.size():
		var color: Color = COLORES_LUCES[(i + cuadro) % COLORES_LUCES.size()]
		_bombilla(imagen, puntos[i].x + 2, puntos[i].y + 1, color)
	return imagen


# --- Árbol ----------------------------------------------------------------------------


func _arbol() -> Image:
	var imagen := _nueva(ANCHO_ARBOL, ALTO_ARBOL)
	_rect(imagen, 21, 68, 6, 12, TRONCO)
	_rect(imagen, 24, 68, 3, 12, TRONCO_OSCURO)
	_piso_arbol(imagen, 10, 30, 2, 12)
	_piso_arbol(imagen, 24, 46, 4, 17)
	_piso_arbol(imagen, 40, 70, 6, 22)
	for bola: Array in BOLAS_ARBOL:
		var color: Color = COLORES_LUCES[bola[2] as int]
		_disco(imagen, bola[0] as int, bola[1] as int, 2.5, color)
		_p(imagen, (bola[0] as int) - 1, (bola[1] as int) - 1, color.lightened(0.6))
	_contornear(imagen)
	_estrella(imagen, 24, 6)
	return imagen


func _piso_arbol(imagen: Image, y0: int, y1: int, ancho0: int, ancho1: int) -> void:
	var cx: int = ANCHO_ARBOL / 2
	for y: int in range(y0, y1):
		var t: float = float(y - y0) / float(y1 - y0 - 1)
		var mitad: int = roundi(lerpf(float(ancho0), float(ancho1), t))
		for x: int in range(cx - mitad, cx + mitad):
			var color: Color = ABETO_CLARO if x < cx - mitad / 2 else ABETO
			if x >= cx + mitad / 2:
				color = ABETO_OSCURO
			_p(imagen, x, y, color)
		_p(imagen, cx - mitad, y1 - 1, ABETO_OSCURO)


func _estrella(imagen: Image, cx: int, cy: int) -> void:
	_rect(imagen, cx - 1, cy - 4, 3, 9, ORO)
	_rect(imagen, cx - 4, cy - 1, 9, 3, ORO)
	_rect(imagen, cx - 2, cy - 2, 5, 5, ORO)
	_p(imagen, cx - 1, cy - 1, Color("fff3a8"))
	_p(imagen, cx, cy - 1, Color("fff3a8"))
	for esquina: Vector2i in [Vector2i(-3, -3), Vector2i(3, -3), Vector2i(-3, 3), Vector2i(3, 3)]:
		_p(imagen, cx + esquina.x, cy + esquina.y, Color("d9a82a"))


func _arbol_luces_cuadro(cuadro: int) -> Image:
	var imagen := _nueva(ANCHO_ARBOL, ALTO_ARBOL)
	for i: int in LUCES_ARBOL.size():
		var color: Color = COLORES_LUCES[(i + cuadro) % COLORES_LUCES.size()]
		var punto: Array = LUCES_ARBOL[i] as Array
		_bombilla(imagen, punto[0] as int, punto[1] as int, color)
	return imagen


# --- Muñecos --------------------------------------------------------------------------


func _hoja_muneco() -> Image:
	var hoja := _nueva(ANCHO_MUNECO * CUADROS_MUNECO, ALTO_MUNECO * 2)
	var area := Rect2i(0, 0, ANCHO_MUNECO, ALTO_MUNECO)
	for cuadro: int in CUADROS_MUNECO:
		hoja.blit_rect(_muneco_nieve(cuadro), area, Vector2i(cuadro * ANCHO_MUNECO, 0))
		hoja.blit_rect(_papa_noel(cuadro), area, Vector2i(cuadro * ANCHO_MUNECO, ALTO_MUNECO))
	return hoja


func _muneco_nieve(cuadro: int) -> Image:
	var imagen := _nueva(ANCHO_MUNECO, ALTO_MUNECO)
	var sube: int = 1 if cuadro == 1 else 0
	_rama(imagen, 8, 26 - (3 if cuadro == 2 else 0), -1)
	_rama(imagen, 24, 26, 1)
	_bola_de_nieve(imagen, 16, 38, 9)
	_bola_de_nieve(imagen, 16, 25, 7)
	_bola_de_nieve(imagen, 16, 13 - sube, 5)
	_rect(imagen, 14, 12 - sube, 1, 1, NEGRO)
	_rect(imagen, 18, 12 - sube, 1, 1, NEGRO)
	_rect(imagen, 16, 14 - sube, 4, 1, NARANJA)
	_rect(imagen, 15, 27, 2, 2, NEGRO)
	_rect(imagen, 15, 32, 2, 2, NEGRO)
	_rect(imagen, 10, 18 - sube, 12, 3, ROJO)
	_rect(imagen, 19, 21 - sube, 3, 5 + cuadro, ROJO)
	_rect(imagen, 11, 6 - sube, 10, 1, NEGRO)
	_rect(imagen, 12, 1 - sube, 8, 5, NEGRO)
	_rect(imagen, 12, 4 - sube, 8, 1, ROJO)
	_contornear(imagen)
	return imagen


func _bola_de_nieve(imagen: Image, cx: int, cy: int, radio: int) -> void:
	_disco(imagen, cx, cy, float(radio), NIEVE)
	for j: int in range(-radio, radio + 1):
		for i: int in range(radio / 2, radio + 1):
			var distancia: float = Vector2(i, j).length()
			if distancia <= float(radio) and distancia > float(radio) - 2.0:
				_p(imagen, cx + i, cy + j, NIEVE_SOMBRA)


func _rama(imagen: Image, x: int, y: int, lado: int) -> void:
	for i: int in 6:
		_p(imagen, x + lado * i, y - i / 2, MADERA)
	_p(imagen, x + lado * 5, y - 4, MADERA)


func _papa_noel(cuadro: int) -> Image:
	var imagen := _nueva(ANCHO_MUNECO, ALTO_MUNECO)
	_rect(imagen, 10, 42, 5, 6, NEGRO)
	_rect(imagen, 17, 42, 5, 6, NEGRO)
	for y: int in range(18, 43):
		var mitad: int = 6 + (y - 18) / 4
		_rect(imagen, 16 - mitad, y, mitad * 2, 1, ROJO)
		_p(imagen, 16 + mitad - 1, y, ROJO_SOMBRA)
	_rect(imagen, 9, 40, 14, 3, NIEVE)
	_rect(imagen, 15, 20, 2, 20, NIEVE)
	_rect(imagen, 9, 30, 14, 3, NEGRO)
	_rect(imagen, 14, 30, 4, 3, ORO)
	_brazos_noel(imagen, cuadro == 2)
	_cabeza_noel(imagen, 1 if cuadro == 1 else 0)
	_contornear(imagen)
	return imagen


func _brazos_noel(imagen: Image, saludando: bool) -> void:
	_rect(imagen, 6, 22, 3, 10, ROJO)
	_rect(imagen, 6, 31, 3, 3, NIEVE)
	if saludando:
		_rect(imagen, 23, 12, 3, 10, ROJO)
		_rect(imagen, 23, 9, 3, 3, NIEVE)
	else:
		_rect(imagen, 23, 22, 3, 10, ROJO)
		_rect(imagen, 23, 31, 3, 3, NIEVE)


func _cabeza_noel(imagen: Image, bulto: int) -> void:
	_rect(imagen, 11, 8, 10, 9, PIEL)
	_rect(imagen, 11, 8, 10, 1, PIEL_SOMBRA)
	_rect(imagen, 13, 11, 1, 1, NEGRO)
	_rect(imagen, 18, 11, 1, 1, NEGRO)
	_rect(imagen, 10, 14, 12, 8, NIEVE)
	_rect(imagen, 14, 13, 4, 1, MEJILLA)
	_rect(imagen, 11, 6, 10, 3, NIEVE)
	for y: int in range(0, 6):
		_rect(imagen, 11 + y / 2, y + 1, 10 - y / 2, 1, ROJO)
	_disco(imagen, 10 + bulto * 2, 2 + bulto, 2.0, NIEVE)


# --- Clima ----------------------------------------------------------------------------


func _bola() -> Image:
	var imagen := _nueva(8, 8)
	_disco(imagen, 4, 5, 3.0, Color("e6e6e6"))
	_rect(imagen, 3, 1, 2, 1, Color("b0b0b0"))
	_p(imagen, 4, 6, Color("b4b4b4"))
	_p(imagen, 5, 6, Color("b4b4b4"))
	_p(imagen, 5, 5, Color("c8c8c8"))
	_p(imagen, 3, 4, Color.WHITE)
	_p(imagen, 3, 3, Color.WHITE)
	return imagen


func _hilo_viento() -> Image:
	var imagen := _nueva(1, 16)
	for y: int in 16:
		var alfa: float = sin(PI * (float(y) + 0.5) / 16.0)
		imagen.set_pixel(0, y, Color(1, 1, 1, alfa))
	return imagen


# --- Piso y bosque nevados -------------------------------------------------------------


func _azar() -> RandomNumberGenerator:
	var azar := RandomNumberGenerator.new()
	azar.seed = SEMILLA_NIEVE
	return azar


func _cargar_original(nombre: String) -> Image:
	var imagen: Image = Image.load_from_file(ProjectSettings.globalize_path(CARPETA_BASE + nombre + ".png"))
	imagen.convert(Image.FORMAT_RGBA8)
	return imagen


func _pasto_nevado() -> Image:
	var azar: RandomNumberGenerator = _azar()
	var imagen := _nueva(LADO_BALDOSA, LADO_BALDOSA)
	for y: int in LADO_BALDOSA:
		for x: int in LADO_BALDOSA:
			imagen.set_pixel(x, y, _nieve_al_azar(azar))
	for i: int in MANCHAS_DE_SOMBRA:
		_mancha_de_sombra(imagen, azar.randi_range(0, LADO_BALDOSA - 1), azar.randi_range(0, LADO_BALDOSA - 1))
	for i: int in BROTES_DE_PASTO:
		_brote(imagen, azar.randi_range(1, LADO_BALDOSA - 2), azar.randi_range(3, LADO_BALDOSA - 2), azar)
	return imagen


func _nieve_al_azar(azar: RandomNumberGenerator) -> Color:
	var dado: float = azar.randf()
	if dado < PROBABILIDAD_NIEVE_AZULADA:
		return NIEVE_AZULADA
	if dado < PROBABILIDAD_NIEVE_AZULADA + PROBABILIDAD_NIEVE_MEDIA:
		return NIEVE_MEDIA
	return NIEVE


## Sombra suave: dos filas de 4 y 3 píxeles; envuelve los bordes para que el mosaico encaje.
func _mancha_de_sombra(imagen: Image, x: int, y: int) -> void:
	for i: int in 4:
		imagen.set_pixel((x + i) % LADO_BALDOSA, y, NIEVE_SOMBRA_PROFUNDA)
	for i: int in 3:
		imagen.set_pixel((x + i + 1) % LADO_BALDOSA, (y + 1) % LADO_BALDOSA, NIEVE_SOMBRA)


func _brote(imagen: Image, x: int, y: int, azar: RandomNumberGenerator) -> void:
	var alto: int = azar.randi_range(2, 3)
	for k: int in alto:
		imagen.set_pixel(x, y - k, BROTE_CLARO if k == alto - 1 else BROTE_OSCURO)
	if azar.randf() < 0.5:
		imagen.set_pixel(x + 1, y - 1, BROTE_CLARO)


func _sendero_nevado() -> Image:
	var azar: RandomNumberGenerator = _azar()
	var imagen: Image = _cargar_original("sendero")
	for i: int in COPOS_EN_SENDERO:
		var x: int = azar.randi_range(0, LADO_BALDOSA - 1)
		var y: int = azar.randi_range(0, LADO_BALDOSA - 1)
		imagen.set_pixel(x, y, NIEVE if azar.randf() < 0.6 else NIEVE_AZULADA)
	return imagen


## Franja de nieve pegada al lado superior; el Sendero la gira hacia cada lado sin vecino.
func _borde_nieve_sendero() -> Image:
	var azar: RandomNumberGenerator = _azar()
	var imagen := _nueva(LADO_BALDOSA, LADO_BALDOSA)
	for x: int in LADO_BALDOSA:
		var profundidad: int = PROFUNDIDAD_BORDE_MINIMA + azar.randi_range(0, PROFUNDIDAD_BORDE_EXTRA)
		for y: int in profundidad:
			imagen.set_pixel(x, y, NIEVE if y < profundidad - 1 else NIEVE_AZULADA)
		imagen.set_pixel(x, profundidad, Color(NIEVE_SOMBRA_PROFUNDA, 0.55))
	return imagen


## Árbol o arbusto con nieve sobre lo más alto de cada columna de copa (el verde conserva su forma).
func _copa_nevada(nombre: String) -> Image:
	var azar: RandomNumberGenerator = _azar()
	var imagen: Image = _cargar_original(nombre)
	var original: Image = imagen.duplicate() as Image
	for x: int in imagen.get_width():
		for y: int in imagen.get_height():
			var arriba_es_opaco: bool = y > 0 and original.get_pixel(x, y - 1).a > 0.5
			if _es_copa(original.get_pixel(x, y)) and not arriba_es_opaco:
				_nevar_columna(imagen, original, x, y, azar)
	return imagen


func _nevar_columna(
	imagen: Image, original: Image, x: int, y: int, azar: RandomNumberGenerator
) -> void:
	var capas: int = CAPAS_DE_NIEVE_EN_COPA + (1 if azar.randf() < PROBABILIDAD_CAPA_EXTRA_COPA else 0)
	for k: int in capas:
		if y + k >= imagen.get_height() or not _es_copa(original.get_pixel(x, y + k)):
			return
		imagen.set_pixel(x, y + k, NIEVE if k < capas - 1 else NIEVE_AZULADA)


func _es_copa(color: Color) -> bool:
	return color.a > 0.5 and color.g >= color.r


# --- SpriteFrames (texto, como el generador del caballo) -------------------------------


func _frames(png: String, base: String, ancho: int, alto: int, anims: Array) -> void:
	var subs: String = ""
	var textos: PackedStringArray = []
	var total: int = 2
	for anim: Array in anims:
		var cuadros: PackedStringArray = []
		for c: int in anim[2] as int:
			var id: String = "%s_%d_%d" % [anim[0], anim[1], c]
			subs += '[sub_resource type="AtlasTexture" id="%s"]\natlas = ExtResource("1_hoja")\n' % id
			subs += "region = Rect2(%d, %d, %d, %d)\n\n" % [c * ancho, (anim[1] as int) * alto, ancho, alto]
			cuadros.append('{\n"duration": 1.0,\n"texture": SubResource("%s")\n}' % id)
			total += 1
		var modelo: String = '{\n"frames": [%s],\n"loop": true,\n"name": &"%s",\n"speed": %s\n}'
		textos.append(modelo % [", ".join(cuadros), anim[0], str(anim[3])])
	var texto: String = '[gd_resource type="SpriteFrames" load_steps=%d format=3]\n\n' % total
	texto += '[ext_resource type="Texture2D" path="%s" id="1_hoja"]\n\n' % (CARPETA + png)
	texto += subs + "[resource]\nanimations = [" + ", ".join(textos) + "]\n"
	var archivo := FileAccess.open(CARPETA + base + "_frames.tres", FileAccess.WRITE)
	archivo.store_string(texto)
