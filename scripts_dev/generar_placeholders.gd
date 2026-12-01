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
const TALLO_MARCHITO := Color("a8923a")
const HOJA_MARCHITA := Color("c9b04a")
const TALLO_MUERTO := Color("6b4a2a")
const HOJA_SECA := Color("8a5a2e")
const SACO := Color("c9a46a")
const SACO_SOMBRA := Color("a07e48")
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
const ALTO_CAMA: int = 64
const MANTA := Color("c4483a")
const MANTA_OSCURA := Color("8f3026")
const ALMOHADA := Color("f2efe6")
const LADO_CASA: int = 96
const TECHO := Color("a8402f")
const TECHO_OSCURO := Color("7d2e22")
const PARED_CASA := Color("e3cfa4")
const PARED_CASA_SOMBRA := Color("c9b58a")
const PISO_MADERA := Color("b88a52")
const PISO_MADERA_VETA := Color("9d7342")
const PARED_INTERIOR := Color("8a6a4a")
const PARED_INTERIOR_JUNTA := Color("6e533a")
const ALTO_ARBOL: int = 64
const PINO := Color("2f6b3a")
const PINO_CLARO := Color("3f8a4a")
const PINO_OSCURO := Color("224d2b")
const COPA_ANDINA := Color("3d7d3a")
const COPA_ANDINA_CLARA := Color("56a04a")
const TRONCO := Color("6b4423")
const TRONCO_OSCURO := Color("4d301a")
const ARBUSTO_VERDE := Color("3f8f3a")
const ARBUSTO_CLARO := Color("5cb04a")
const BAYA := Color("c0392b")
const ROCA_GRIS := Color("8d9199")
const ROCA_CLARA := Color("b3b7be")
const ROCA_OSCURA := Color("5f636b")
const SENDERO_TIERRA := Color("b08a5a")
const SENDERO_PIEDRA := Color("8f6c42")
const SENDERO_CLARO := Color("c7a374")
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
	_guardar("lulo_plantula", _plantula())
	_guardar("lulo_vegetativo", _crecimiento())
	_guardar("lulo_floracion", _floracion())
	_guardar("lulo_fructificacion", _fructificacion())
	_guardar("lulo_maduracion", _cosecha())
	_guardar("lulo_marchito", _marchito())
	_guardar("lulo_muerto", _muerto())
	_guardar("jugador", _jugador())
	_guardar("resaltado", _resaltado())
	_guardar("icono_lulo", _icono_lulo())
	_guardar("icono_semilla_lulo", _icono_semilla())
	_guardar("icono_canasta", _icono_canasta())
	_guardar("icono_azada", _icono_azada())
	_guardar("icono_regadera", _icono_regadera())
	_guardar("icono_abono", _icono_abono())
	_guardar("casilla", _casilla())
	_guardar("cama", _cama())
	_guardar("casa_exterior", _casa_exterior())
	_guardar("piso_madera", _piso_madera())
	_guardar("pared_interior", _pared_interior())
	_guardar("puerta_salida", _puerta_salida())
	_guardar("cerca_horizontal", _cerca_horizontal())
	_guardar("cerca_vertical", _cerca_vertical())
	_guardar("cerca_esquina", _cerca_esquina())
	_guardar("porton_abierto", _porton_abierto())
	_guardar("sendero", _sendero())
	_guardar("arbol", _pino())
	_guardar("arbol_2", _arbol_andino())
	_guardar("arbusto", _arbusto())
	_guardar("roca", _roca())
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


func _plantula() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_tallo(imagen, 11)
	_hojas(imagen, 19, 5)
	_hojas(imagen, 14, 4)
	_rect(imagen, 14, 16, 4, 2, HOJA)
	return imagen


func _marchito() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 15, 14, 2, 14, TALLO_MARCHITO)
	_rect(imagen, 16, 11, 5, 2, TALLO_MARCHITO)
	_rect(imagen, 20, 11, 2, 6, TALLO_MARCHITO)
	_rect(imagen, 8, 18, 7, 2, HOJA_MARCHITA)
	_rect(imagen, 8, 20, 2, 5, HOJA_MARCHITA)
	_rect(imagen, 17, 20, 7, 2, HOJA_MARCHITA)
	_rect(imagen, 22, 22, 2, 5, HOJA_MARCHITA)
	_rect(imagen, 18, 8, 6, 2, HOJA_MARCHITA)
	return imagen


func _muerto() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 15, 20, 2, 8, TALLO_MUERTO)
	_rect(imagen, 16, 18, 4, 2, TALLO_MUERTO)
	_rect(imagen, 12, 24, 3, 1, TALLO_MUERTO)
	_rect(imagen, 20, 24, 3, 1, HOJA_SECA)
	_rect(imagen, 9, 26, 4, 2, HOJA_SECA)
	_rect(imagen, 20, 26, 4, 2, HOJA_SECA)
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


func _icono_abono() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 8, 8, 16, 20, SACO)
	_rect(imagen, 8, 8, 16, 3, SACO_SOMBRA)
	_rect(imagen, 8, 25, 16, 3, SACO_SOMBRA)
	_rect(imagen, 11, 5, 10, 4, SACO_SOMBRA)
	_disco(imagen, 16, 18, 4, TALLO)
	_disco(imagen, 16, 18, 2, HOJA)
	return imagen


func _casilla() -> Image:
	var imagen := _imagen(FONDO_CASILLA)
	for i in LADO:
		for borde: int in [0, 1, LADO - 2, LADO - 1]:
			imagen.set_pixel(i, borde, MARCO_CASILLA)
			imagen.set_pixel(borde, i, MARCO_CASILLA)
	return imagen


func _cama() -> Image:
	var imagen := Image.create(LADO, ALTO_CAMA, false, Image.FORMAT_RGBA8)
	_rect(imagen, 2, 0, 28, ALTO_CAMA - 2, MADERA_OSCURA)
	_rect(imagen, 4, 2, 24, ALTO_CAMA - 6, ALMOHADA)
	_rect(imagen, 7, 5, 18, 10, Color.WHITE)
	_rect(imagen, 4, 20, 24, ALTO_CAMA - 24, MANTA)
	_rect(imagen, 4, 20, 24, 2, MANTA_OSCURA)
	_rect(imagen, 4, ALTO_CAMA - 8, 24, 2, MANTA_OSCURA)
	_rect(imagen, 2, ALTO_CAMA - 4, 4, 4, MADERA_OSCURA)
	_rect(imagen, 26, ALTO_CAMA - 4, 4, 4, MADERA_OSCURA)
	return imagen


func _casa_exterior() -> Image:
	var imagen := Image.create(LADO_CASA, LADO_CASA, false, Image.FORMAT_RGBA8)
	imagen.fill(TRANSPARENTE)
	_rect(imagen, 0, 0, LADO_CASA, 40, TECHO)
	for y: int in [10, 20, 30]:
		_rect(imagen, 0, y, LADO_CASA, 2, TECHO_OSCURO)
	_rect(imagen, 0, 38, LADO_CASA, 3, TECHO_OSCURO)
	_rect(imagen, 4, 41, LADO_CASA - 8, LADO_CASA - 41, PARED_CASA)
	_rect(imagen, 4, 41, LADO_CASA - 8, 3, PARED_CASA_SOMBRA)
	_rect(imagen, 12, 54, 16, 16, MADERA_OSCURA)
	_rect(imagen, 14, 56, 12, 12, AGUA)
	_rect(imagen, 68, 54, 16, 16, MADERA_OSCURA)
	_rect(imagen, 70, 56, 12, 12, AGUA)
	_rect(imagen, 38, 56, 20, 40, MADERA_OSCURA)
	_rect(imagen, 40, 58, 16, 38, MADERA)
	_rect(imagen, 52, 78, 2, 2, SOMBRERO)
	return imagen


func _piso_madera() -> Image:
	var imagen := _imagen(PISO_MADERA)
	for y: int in [0, 8, 16, 24]:
		_rect(imagen, 0, y, LADO, 1, PISO_MADERA_VETA)
	for punto: Vector2i in [Vector2i(10, 0), Vector2i(22, 8), Vector2i(6, 16), Vector2i(18, 24)]:
		_rect(imagen, punto.x, punto.y, 1, 8, PISO_MADERA_VETA)
	return imagen


func _pared_interior() -> Image:
	var imagen := _imagen(PARED_INTERIOR)
	for x: int in [0, 16]:
		_rect(imagen, x, 0, 1, LADO, PARED_INTERIOR_JUNTA)
	_rect(imagen, 0, LADO - 3, LADO, 3, PARED_INTERIOR_JUNTA)
	return imagen


func _puerta_salida() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_rect(imagen, 4, 0, 24, LADO, MADERA_OSCURA)
	_rect(imagen, 7, 3, 18, LADO - 3, MADERA)
	_rect(imagen, 21, 16, 2, 2, SOMBRERO)
	return imagen


func _poste(imagen: Image, x: int, y: int, ancho: int, alto: int) -> void:
	_rect(imagen, x, y, ancho, alto, MADERA_OSCURA)
	_rect(imagen, x + 1, y + 1, ancho - 2, alto - 2, MADERA)


func _cerca_horizontal() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	for y: int in [9, 17]:
		_rect(imagen, 0, y, LADO, 5, MADERA_OSCURA)
		_rect(imagen, 0, y + 1, LADO, 3, MADERA)
	_poste(imagen, 12, 5, 7, 22)
	return imagen


func _cerca_vertical() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	for x: int in [9, 17]:
		_rect(imagen, x, 0, 6, LADO, MADERA_OSCURA)
		_rect(imagen, x + 1, 0, 4, LADO, MADERA)
	_poste(imagen, 7, 12, 18, 8)
	return imagen


func _cerca_esquina() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	for y: int in [9, 17]:
		_rect(imagen, 14, y, LADO - 14, 5, MADERA_OSCURA)
		_rect(imagen, 14, y + 1, LADO - 14, 3, MADERA)
	for x: int in [9, 17]:
		_rect(imagen, x, 14, 6, LADO - 14, MADERA_OSCURA)
		_rect(imagen, x + 1, 14, 4, LADO - 14, MADERA)
	_poste(imagen, 8, 5, 8, 22)
	return imagen


func _porton_abierto() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_poste(imagen, 12, 0, 8, 10)
	for y: int in [2, 6]:
		_rect(imagen, 1, y, 11, 2, MADERA_OSCURA)
		_rect(imagen, 1, y, 11, 1, MADERA)
	_rect(imagen, 1, 2, 2, 6, MADERA_OSCURA)
	return imagen


func _sendero() -> Image:
	var imagen := _imagen(SENDERO_TIERRA)
	for y in LADO:
		for x in LADO:
			var n: int = _ruido(x + 3, y + 11)
			if n < 9:
				imagen.set_pixel(x, y, SENDERO_PIEDRA)
			elif n > 93:
				imagen.set_pixel(x, y, SENDERO_CLARO)
	return imagen


func _tronco(imagen: Image) -> void:
	_rect(imagen, 13, 44, 6, 20, TRONCO)
	_rect(imagen, 13, 44, 2, 20, TRONCO_OSCURO)
	_rect(imagen, 11, 60, 10, 4, TRONCO)


func _capa_de_pino(imagen: Image, cima: int, alto: int, medio_ancho: int) -> void:
	for fila in alto:
		var mitad: int = 1 + fila * medio_ancho / alto
		var y: int = cima + fila
		_rect(imagen, 16 - mitad, y, mitad * 2, 1, PINO)
		_rect(imagen, 16 - mitad, y, maxi(1, mitad / 2), 1, PINO_CLARO)
		_rect(imagen, 16 + mitad - 2, y, 2, 1, PINO_OSCURO)


func _pino() -> Image:
	var imagen := Image.create(LADO, ALTO_ARBOL, false, Image.FORMAT_RGBA8)
	_tronco(imagen)
	_capa_de_pino(imagen, 28, 22, 14)
	_capa_de_pino(imagen, 16, 22, 11)
	_capa_de_pino(imagen, 4, 22, 8)
	return imagen


func _arbol_andino() -> Image:
	var imagen := Image.create(LADO, ALTO_ARBOL, false, Image.FORMAT_RGBA8)
	_tronco(imagen)
	_disco(imagen, 9, 34, 9, COPA_ANDINA)
	_disco(imagen, 22, 34, 9, COPA_ANDINA)
	_disco(imagen, 16, 22, 14, COPA_ANDINA)
	_disco(imagen, 12, 17, 5, COPA_ANDINA_CLARA)
	_disco(imagen, 20, 28, 3, PINO_OSCURO)
	return imagen


func _arbusto() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_disco(imagen, 10, 23, 7, ARBUSTO_VERDE)
	_disco(imagen, 22, 22, 8, ARBUSTO_VERDE)
	_disco(imagen, 16, 17, 8, ARBUSTO_VERDE)
	_disco(imagen, 13, 14, 3, ARBUSTO_CLARO)
	for punto: Vector2i in [Vector2i(9, 24), Vector2i(21, 19), Vector2i(17, 14)]:
		_disco(imagen, punto.x, punto.y, 1, BAYA)
	return imagen


func _roca() -> Image:
	var imagen := _imagen(TRANSPARENTE)
	_disco(imagen, 16, 20, 9, ROCA_OSCURA)
	_disco(imagen, 11, 22, 6, ROCA_OSCURA)
	_disco(imagen, 22, 22, 6, ROCA_OSCURA)
	_disco(imagen, 16, 19, 8, ROCA_GRIS)
	_disco(imagen, 13, 16, 3, ROCA_CLARA)
	return imagen
