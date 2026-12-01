extends SceneTree
## Genera el arte provisional propio (PNG de 32x32) en res://assets/sprites/.
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_placeholders.gd
## Luego: godot --headless --path lulo-valley --import  (crea los .import)

const LADO: int = 32
const CARPETA: String = "res://assets/sprites/"
const TRANSPARENTE := Color(0, 0, 0, 0)

const VERDE_PASTO := Color("5a9e3c")
const VERDE_PASTO_OSCURO := Color("4a8530")
const VERDE_PASTO_CLARO := Color("73b84a")
const TIERRA_BRUTA := Color("7d6a45")
const TIERRA_SECA := Color("b98f5c")
const TIERRA_SECA_SURCO := Color("9c7648")
const TIERRA_HUMEDA := Color("5a3a22")
const TIERRA_HUMEDA_SURCO := Color("43291a")
const TALLO := Color("3f7d2c")
const HOJA := Color("5fae3f")
const SEMILLA := Color("e8d9a8")
const FLOR_BLANCA := Color("fafafa")
const FLOR_MORADA := Color("9a5bd0")
const FRUTO_VERDE := Color("7fc24a")
const FRUTO_NARANJA := Color("f08a1c")
const FRUTO_BORDE := Color("b85a0a")
const PIEL := Color("f0c8a0")
const CAMISA := Color("3a6fc4")
const PANTALON := Color("4a3a2a")
const SOMBRERO := Color("d9b24a")
const RESALTADO := Color("fff2a0")
const MARCO_CASILLA := Color("3b2a1a")
const FONDO_CASILLA := Color(0.18, 0.13, 0.09, 0.85)
const MADERA := Color("a8743a")
const MADERA_OSCURA := Color("7a5025")
const METAL := Color("b9c2cc")
const AGUA := Color("4aa3e0")
const SURCOS_Y: Array[int] = [5, 13, 21, 29]
const PUNTOS_FRUTO: Array[Vector2i] = [
	Vector2i(9, 14), Vector2i(23, 13), Vector2i(15, 7), Vector2i(8, 21), Vector2i(24, 20)
]


func _init() -> void:
	_guardar("pasto", _pasto())
	_guardar("tierra_sin_preparar", _tierra_bruta())
	_guardar("tierra_preparada_seca", _tierra_surcos(TIERRA_SECA, TIERRA_SECA_SURCO))
	_guardar("tierra_preparada_humeda", _tierra_surcos(TIERRA_HUMEDA, TIERRA_HUMEDA_SURCO))
	_guardar("lulo_semilla", _semilla())
	_guardar("lulo_germinacion", _germinacion())
	_guardar("lulo_crecimiento", _crecimiento())
	_guardar("lulo_floracion", _floracion())
	_guardar("lulo_fructificacion", _fructificacion())
	_guardar("lulo_cosecha", _cosecha())
	_guardar("jugador", _jugador())
	_guardar("resaltado", _resaltado())
	_guardar("icono_lulo", _icono_lulo())
	_guardar("icono_semilla_lulo", _icono_semilla())
	_guardar("icono_canasta", _icono_canasta())
	_guardar("icono_azada", _icono_azada())
	_guardar("icono_regadera", _icono_regadera())
	_guardar("casilla", _casilla())
	quit()


func _guardar(nombre: String, imagen: Image) -> void:
	var ruta: String = ProjectSettings.globalize_path(CARPETA + nombre + ".png")
	var error: Error = imagen.save_png(ruta)
	if error != OK:
		printerr("No se pudo guardar ", ruta, ": ", error)
		quit(1)
	print("Generado ", ruta)


func _imagen(relleno: Color) -> Image:
	var imagen := Image.create(LADO, LADO, false, Image.FORMAT_RGBA8)
	imagen.fill(relleno)
	return imagen


func _ruido(x: int, y: int) -> int:
	return int(absf(sin(x * 12.9898 + y * 78.233) * 43758.5453)) % 100


func _rect(imagen: Image, x: int, y: int, ancho: int, alto: int, color: Color) -> void:
	imagen.fill_rect(Rect2i(x, y, ancho, alto), color)


func _disco(imagen: Image, cx: int, cy: int, radio: int, color: Color) -> void:
	for y in range(cy - radio, cy + radio + 1):
		for x in range(cx - radio, cx + radio + 1):
			if Vector2(x - cx, y - cy).length() <= radio + 0.3:
				imagen.set_pixel(x, y, color)


func _pasto() -> Image:
	var imagen := _imagen(VERDE_PASTO)
	for y in LADO:
		for x in LADO:
			var n: int = _ruido(x, y)
			if n < 8:
				imagen.set_pixel(x, y, VERDE_PASTO_OSCURO)
			elif n > 94:
				imagen.set_pixel(x, y, VERDE_PASTO_CLARO)
	return imagen


func _tierra_bruta() -> Image:
	var imagen := _imagen(TIERRA_BRUTA)
	for y in LADO:
		for x in LADO:
			var n: int = _ruido(x + 7, y + 3)
			if n < 10:
				imagen.set_pixel(x, y, TIERRA_BRUTA.darkened(0.2))
			elif n > 92:
				imagen.set_pixel(x, y, VERDE_PASTO_OSCURO)
	return imagen


func _tierra_surcos(base: Color, surco: Color) -> Image:
	var imagen := _imagen(base)
	for y: int in SURCOS_Y:
		_rect(imagen, 0, y, LADO, 2, surco)
	return imagen


func _tallo(imagen: Image, alto: int) -> void:
	_rect(imagen, 15, 28 - alto, 2, alto, TALLO)


func _hojas(imagen: Image, y: int, apertura: int) -> void:
	_rect(imagen, 15 - apertura, y, apertura, 2, HOJA)
	_rect(imagen, 17, y, apertura, 2, HOJA)


func _semilla() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 13, 22, 6, 3, TIERRA_HUMEDA_SURCO)
	_rect(imagen, 14, 21, 4, 1, SEMILLA)
	_rect(imagen, 15, 22, 2, 1, SEMILLA)
	return imagen


func _germinacion() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_tallo(imagen, 6)
	_hojas(imagen, 21, 4)
	return imagen


func _crecimiento() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_tallo(imagen, 16)
	_hojas(imagen, 18, 6)
	_hojas(imagen, 12, 5)
	_rect(imagen, 14, 10, 4, 2, HOJA)
	return imagen


func _planta_alta(imagen: Image) -> void:
	_tallo(imagen, 18)
	_hojas(imagen, 20, 7)
	_hojas(imagen, 14, 6)
	_hojas(imagen, 9, 4)


func _flor(imagen: Image, cx: int, cy: int, petalo: Color) -> void:
	_rect(imagen, cx - 1, cy - 2, 3, 5, petalo)
	_rect(imagen, cx - 2, cy - 1, 5, 3, petalo)
	_rect(imagen, cx, cy, 1, 1, SOMBRERO)


func _floracion() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_planta_alta(imagen)
	_flor(imagen, 9, 13, FLOR_BLANCA)
	_flor(imagen, 23, 12, FLOR_MORADA)
	_flor(imagen, 16, 6, FLOR_BLANCA)
	_flor(imagen, 8, 20, FLOR_MORADA)
	_flor(imagen, 24, 19, FLOR_BLANCA)
	return imagen


func _fruto(imagen: Image, cx: int, cy: int, color: Color, borde: Color) -> void:
	_disco(imagen, cx, cy, 3, borde)
	_disco(imagen, cx, cy, 2, color)


func _fructificacion() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_planta_alta(imagen)
	for punto: Vector2i in PUNTOS_FRUTO:
		_fruto(imagen, punto.x, punto.y, FRUTO_VERDE, TALLO)
	return imagen


func _cosecha() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_planta_alta(imagen)
	for punto: Vector2i in PUNTOS_FRUTO:
		_fruto(imagen, punto.x, punto.y, FRUTO_NARANJA, FRUTO_BORDE)
	return imagen


func _jugador() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 9, 5, 14, 3, SOMBRERO)
	_rect(imagen, 12, 2, 8, 4, SOMBRERO)
	_rect(imagen, 11, 8, 10, 7, PIEL)
	_rect(imagen, 13, 10, 2, 2, Color.BLACK)
	_rect(imagen, 17, 10, 2, 2, Color.BLACK)
	_rect(imagen, 9, 15, 14, 9, CAMISA)
	_rect(imagen, 6, 16, 3, 7, CAMISA)
	_rect(imagen, 23, 16, 3, 7, CAMISA)
	_rect(imagen, 11, 24, 10, 6, PANTALON)
	_rect(imagen, 10, 29, 5, 2, Color.BLACK)
	_rect(imagen, 17, 29, 5, 2, Color.BLACK)
	return imagen


func _resaltado() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	for i in LADO:
		for borde: int in [0, LADO - 1]:
			imagen.set_pixel(i, borde, RESALTADO)
			imagen.set_pixel(borde, i, RESALTADO)
	return imagen


func _icono_lulo() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 15, 3, 2, 5, TALLO)
	_rect(imagen, 17, 5, 5, 2, HOJA)
	_disco(imagen, 16, 17, 10, FRUTO_BORDE)
	_disco(imagen, 16, 17, 8, FRUTO_NARANJA)
	_disco(imagen, 13, 14, 2, FRUTO_NARANJA.lightened(0.35))
	return imagen


func _icono_semilla() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	for punto: Vector2i in [Vector2i(11, 12), Vector2i(20, 14), Vector2i(14, 21)]:
		_disco(imagen, punto.x, punto.y, 4, TIERRA_HUMEDA_SURCO)
		_disco(imagen, punto.x, punto.y, 3, SEMILLA)
	return imagen


func _icono_canasta() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 8, 6, 2, 10, MADERA_OSCURA)
	_rect(imagen, 22, 6, 2, 10, MADERA_OSCURA)
	_rect(imagen, 8, 5, 16, 2, MADERA_OSCURA)
	_rect(imagen, 4, 15, 24, 12, MADERA)
	for y: int in [18, 22]:
		_rect(imagen, 4, y, 24, 1, MADERA_OSCURA)
	_rect(imagen, 4, 15, 24, 1, MADERA_OSCURA)
	_rect(imagen, 4, 26, 24, 1, MADERA_OSCURA)
	return imagen


func _icono_azada() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 14, 4, 3, 24, MADERA)
	_rect(imagen, 7, 4, 12, 4, METAL)
	_rect(imagen, 7, 8, 4, 4, METAL)
	return imagen


func _icono_regadera() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 8, 12, 14, 12, METAL)
	_rect(imagen, 22, 14, 6, 3, METAL)
	_rect(imagen, 27, 12, 3, 7, METAL)
	_rect(imagen, 4, 13, 4, 2, METAL)
	_rect(imagen, 9, 8, 10, 2, METAL)
	_rect(imagen, 28, 21, 2, 4, AGUA)
	return imagen


func _casilla() -> Image:
	var imagen := _imagen(FONDO_CASILLA)
	for i in LADO:
		for borde: int in [0, 1, LADO - 2, LADO - 1]:
			imagen.set_pixel(i, borde, MARCO_CASILLA)
			imagen.set_pixel(borde, i, MARCO_CASILLA)
	return imagen
