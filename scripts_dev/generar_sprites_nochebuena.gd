extends SceneTree
## Genera el arte propio (pixel art) de Nochebuena en res://assets/sprites/nochebuena/. Uso:
##   godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_nochebuena.gd
## Luego: godot --headless --path lulo-valley --import  (crea los .import)
## Hojas: grunon = 4 variantes x 2 cuadros de paso; regalo = 4 colores; trineo = trineo,
## Papá Noel y dos renos (originales, sin nariz brillante). Mira a la izquierda (renos al frente).

const CARPETA: String = "res://assets/sprites/nochebuena/"
const T := Color(0, 0, 0, 0)
const CONTORNO := Color("1d2420")
const BLANCO := Color("f4f0e6")
const NEGRO := Color("1a1a1a")
const ROJO := Color("d63a30")
const ROJO_SOMBRA := Color("a82a24")
const ORO := Color("f5c63a")
const PIEL := Color("f0c8a0")
const MARRON := Color("8a5a32")
const MARRON_CLARO := Color("a87444")
const MARRON_OSCURO := Color("5a3a20")
const CUERNO := Color("d8c9a0")
const COLORES_REGALO: Array[Color] = [
	Color("e8392f"), Color("f5d33a"), Color("3a8bf0"), Color("3fc24a")
]
## Pelaje de cada Gruñón: base, sombra y mechones claros (verdes y grises).
const PELAJES: Array[Array] = [
	[Color("4f9a43"), Color("356f30"), Color("7bc26a")],
	[Color("6f8c5a"), Color("4c6640"), Color("93b07c")],
	[Color("8a9096"), Color("5f656c"), Color("b0b6bb")],
	[Color("5c8f78"), Color("3f6855"), Color("82b59c")],
]
const ANCHO_GRUNON: int = 24
const ALTO_GRUNON: int = 28
const CUADROS_GRUNON: int = 2
const LADO_REGALO: int = 14
const ANCHO_TRINEO: int = 112
const ALTO_TRINEO: int = 44
const ANCHO_RENO: int = 25
const ALTO_RENO: int = 30
const SEMILLA: int = 2412
const PROBABILIDAD_MECHON: float = 0.45


func _init() -> void:
	_guardar(_hoja_grunones(), "grunon_hoja.png")
	_guardar(_hoja_regalos(), "regalo_hoja.png")
	_guardar(_trineo(), "trineo_papa_noel.png")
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


func _elipse(imagen: Image, cx: float, cy: float, rx: float, ry: float, color: Color) -> void:
	for y: int in range(floori(cy - ry), ceili(cy + ry) + 1):
		for x: int in range(floori(cx - rx), ceili(cx + rx) + 1):
			var dx: float = (float(x) - cx) / rx
			var dy: float = (float(y) - cy) / ry
			if dx * dx + dy * dy <= 1.0:
				_p(imagen, x, y, color)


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


func _pegar(hoja: Image, cuadro: Image, indice: int) -> void:
	var origen := Rect2i(Vector2i.ZERO, cuadro.get_size())
	hoja.blit_rect(cuadro, origen, Vector2i(indice * cuadro.get_width(), 0))


# ---------------------------------------------------------------- Gruñones

func _hoja_grunones() -> Image:
	var hoja := _nueva(ANCHO_GRUNON * PELAJES.size() * CUADROS_GRUNON, ALTO_GRUNON)
	for variante: int in PELAJES.size():
		for cuadro: int in CUADROS_GRUNON:
			var imagen := _nueva(ANCHO_GRUNON, ALTO_GRUNON)
			_grunon(imagen, variante, cuadro)
			_pegar(hoja, imagen, variante * CUADROS_GRUNON + cuadro)
	return hoja


## Criatura peluda y de mal genio: cuerpo de mechones, cejas enojadas, ceño fruncido y colmillos.
func _grunon(imagen: Image, variante: int, cuadro: int) -> void:
	var pelaje: Array = PELAJES[variante]
	var base: Color = pelaje[0] as Color
	var sombra: Color = pelaje[1] as Color
	var claro: Color = pelaje[2] as Color
	var paso: int = cuadro
	_pies(imagen, sombra, paso)
	_elipse(imagen, 12.0, 15.0, 9.0, 10.0, base)
	_elipse(imagen, 13.5, 18.0, 7.0, 7.0, sombra)
	_elipse(imagen, 11.0, 13.0, 7.0, 8.0, base)
	_mechones(imagen, claro, sombra, variante)
	_brazos(imagen, base, sombra, paso)
	_cara(imagen, paso)
	_contornear(imagen)


func _pies(imagen: Image, sombra: Color, paso: int) -> void:
	_rect(imagen, 6 + paso, 25, 5, 3, sombra)
	_rect(imagen, 14 - paso, 25, 5, 3, sombra)


func _mechones(imagen: Image, claro: Color, sombra: Color, variante: int) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = SEMILLA + variante
	for x: int in range(3, 22, 2):
		if azar.randf() < PROBABILIDAD_MECHON:
			_rect(imagen, x, 4 + azar.randi_range(0, 2), 2, 3, claro)
	for y: int in range(8, 24, 3):
		_p(imagen, 2 + azar.randi_range(0, 1), y, claro)
		_p(imagen, 21 - azar.randi_range(0, 1), y, sombra)
	_rect(imagen, 10, 2, 2, 3, claro)
	_rect(imagen, 14, 3, 2, 2, claro)
	_rect(imagen, 6, 3, 2, 2, claro)


func _brazos(imagen: Image, base: Color, sombra: Color, paso: int) -> void:
	_rect(imagen, 1, 15 - paso, 4, 6, base)
	_rect(imagen, 19, 14 + paso, 4, 6, base)
	_rect(imagen, 1, 19 - paso, 4, 2, sombra)
	_rect(imagen, 19, 18 + paso, 4, 2, sombra)


func _cara(imagen: Image, paso: int) -> void:
	_rect(imagen, 6, 10, 4, 4, BLANCO)
	_rect(imagen, 14, 10, 4, 4, BLANCO)
	_rect(imagen, 8, 11, 2, 3, NEGRO)
	_rect(imagen, 14, 11, 2, 3, NEGRO)
	_cejas(imagen)
	_rect(imagen, 9, 18 + paso, 6, 1, NEGRO)
	_rect(imagen, 8, 19 + paso, 1, 1, NEGRO)
	_rect(imagen, 15, 19 + paso, 1, 1, NEGRO)
	_p(imagen, 10, 19 + paso, BLANCO)
	_p(imagen, 13, 19 + paso, BLANCO)


## Cejas gruesas que bajan hacia el centro: cara de malgenio.
func _cejas(imagen: Image) -> void:
	for i: int in 5:
		_rect(imagen, 5 + i, 7 + int(i * 0.8), 1, 2, NEGRO)
		_rect(imagen, 18 - i, 7 + int(i * 0.8), 1, 2, NEGRO)


# ---------------------------------------------------------------- regalos

func _hoja_regalos() -> Image:
	var hoja := _nueva(LADO_REGALO * COLORES_REGALO.size(), LADO_REGALO)
	for indice: int in COLORES_REGALO.size():
		var cuadro := _nueva(LADO_REGALO, LADO_REGALO)
		_regalo(cuadro, COLORES_REGALO[indice], indice)
		_contornear(cuadro)
		_pegar(hoja, cuadro, indice)
	return hoja


## Caja con tapa, cinta en cruz y moño; la cinta cambia de color para no confundirlos.
func _regalo(imagen: Image, color: Color, indice: int) -> void:
	var cinta: Color = BLANCO if indice % 2 == 0 else ORO
	_rect(imagen, 2, 5, 10, 8, color)
	_rect(imagen, 2, 5, 10, 2, color.lightened(0.3))
	_rect(imagen, 10, 7, 2, 6, color.darkened(0.3))
	_rect(imagen, 6, 5, 2, 8, cinta)
	_rect(imagen, 2, 8, 10, 2, cinta)
	_rect(imagen, 4, 2, 3, 3, cinta)
	_rect(imagen, 7, 2, 3, 3, cinta)
	_rect(imagen, 6, 3, 2, 2, cinta.darkened(0.25))


# ---------------------------------------------------------------- trineo

func _trineo() -> Image:
	var imagen := _nueva(ANCHO_TRINEO, ALTO_TRINEO)
	_rect(imagen, 22, 25, 34, 1, ORO)
	_reno_mirando_a_la_izquierda(imagen, 0, 4)
	_reno_mirando_a_la_izquierda(imagen, 24, 6)
	_sacos_y_trineo(imagen)
	_papa_noel(imagen)
	_contornear(imagen)
	return imagen


## El trineo mira a la izquierda: los renos tiran hacia allá, con la cabeza y las astas delante.
func _reno_mirando_a_la_izquierda(imagen: Image, x0: int, y0: int) -> void:
	var reno: Image = _nueva(ANCHO_RENO, ALTO_RENO)
	_reno(reno, 0, 0)
	reno.flip_x()
	imagen.blend_rect(reno, Rect2i(0, 0, ANCHO_RENO, ALTO_RENO), Vector2i(x0, y0))


## Reno sencillo en pleno vuelo (dibujado mirando a la derecha): cuerpo pardo, patas recogidas, astas y nariz oscura.
func _reno(imagen: Image, x0: int, y0: int) -> void:
	_elipse(imagen, x0 + 11.0, y0 + 16.0, 9.0, 5.0, MARRON)
	_elipse(imagen, x0 + 11.0, y0 + 18.0, 8.0, 3.0, MARRON_CLARO)
	_rect(imagen, x0 + 3, y0 + 19, 2, 5, MARRON_OSCURO)
	_rect(imagen, x0 + 7, y0 + 20, 2, 4, MARRON_OSCURO)
	_rect(imagen, x0 + 14, y0 + 20, 2, 4, MARRON_OSCURO)
	_rect(imagen, x0 + 17, y0 + 18, 2, 5, MARRON_OSCURO)
	_rect(imagen, x0 + 17, y0 + 8, 5, 6, MARRON)
	_rect(imagen, x0 + 20, y0 + 11, 4, 4, MARRON_CLARO)
	_p(imagen, x0 + 23, y0 + 12, NEGRO)
	_p(imagen, x0 + 19, y0 + 10, NEGRO)
	_rect(imagen, x0 + 17, y0 + 2, 1, 6, CUERNO)
	_rect(imagen, x0 + 15, y0 + 3, 2, 1, CUERNO)
	_rect(imagen, x0 + 19, y0 + 2, 1, 6, CUERNO)
	_rect(imagen, x0 + 20, y0 + 1, 2, 1, CUERNO)
	_rect(imagen, x0 + 2, y0 + 13, 3, 2, MARRON_CLARO)


func _sacos_y_trineo(imagen: Image) -> void:
	_rect(imagen, 52, 21, 56, 10, ROJO)
	_rect(imagen, 52, 21, 56, 2, ROJO.lightened(0.25))
	_rect(imagen, 52, 29, 56, 2, ROJO_SOMBRA)
	_rect(imagen, 104, 15, 6, 8, ROJO)
	_rect(imagen, 104, 15, 6, 2, ORO)
	_rect(imagen, 50, 33, 60, 2, ORO)
	_rect(imagen, 48, 30, 2, 5, ORO)
	_rect(imagen, 46, 28, 2, 3, ORO)
	_rect(imagen, 56, 31, 2, 3, ORO)
	_rect(imagen, 100, 31, 2, 3, ORO)
	_rect(imagen, 86, 12, 14, 12, MARRON_CLARO)
	_rect(imagen, 86, 12, 14, 2, MARRON)
	_rect(imagen, 90, 10, 6, 3, MARRON_CLARO)


func _papa_noel(imagen: Image) -> void:
	_rect(imagen, 66, 12, 12, 11, ROJO)
	_rect(imagen, 66, 18, 12, 2, NEGRO)
	_rect(imagen, 71, 18, 2, 2, ORO)
	_rect(imagen, 67, 3, 10, 9, PIEL)
	_rect(imagen, 66, 8, 12, 7, BLANCO)
	_rect(imagen, 69, 6, 2, 2, NEGRO)
	_rect(imagen, 73, 6, 2, 2, NEGRO)
	_rect(imagen, 71, 8, 2, 2, Color("e89a8a"))
	_rect(imagen, 66, 2, 12, 2, BLANCO)
	_rect(imagen, 67, 0, 9, 2, ROJO)
	_rect(imagen, 64, 1, 3, 3, BLANCO)
	_rect(imagen, 78, 14, 5, 3, ROJO)
	_rect(imagen, 82, 14, 2, 3, BLANCO)
