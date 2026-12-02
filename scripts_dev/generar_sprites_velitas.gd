extends SceneTree
## Genera el arte propio (pixel art) del camino navideño y del Día de las velitas en
## res://assets/sprites/navidad/. Uso:
##   godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_velitas.gd
## Luego: godot --headless --path lulo-valley --import  (crea los .import)
## Hojas: farolito = 4 colores; velita = 4 colores x 3 cuadros (apagada, llama A, llama B).

const CARPETA: String = "res://assets/sprites/navidad/"
const T := Color(0, 0, 0, 0)
const COLORES: Array[Color] = [Color("e8392f"), Color("f5d33a"), Color("3a8bf0"), Color("3fc24a")]
const CONTORNO := Color("1d2a24")
const NIEVE := Color("f4f8ff")
const NIEVE_SOMBRA := Color("c5d8ee")
const ABETO := Color("2f7a3c")
const ABETO_CLARO := Color("43a050")
const ABETO_OSCURO := Color("1f5a2b")
const TRONCO := Color("6b4423")
const TRONCO_OSCURO := Color("4d301a")
const ROJO := Color("d63a30")
const ROJO_SOMBRA := Color("a82a24")
const ORO := Color("f5c63a")
const CERA := Color("f6ecd2")
const CERA_SOMBRA := Color("d9c9a0")
const MECHA := Color("2a2220")
const LLAMA_NUCLEO := Color("fff2a8")
const LLAMA_BORDE := Color("f58a1c")
const ADOQUIN_BASE := Color("8a8f9b")
const ADOQUIN_CLARO := Color("a7acb8")
const ADOQUIN_JUNTA := Color("565b68")
const LADO_ADOQUIN: int = 32
const ALTO_FILA: int = 8
const ANCHO_PIEDRA: int = 16
const SEMILLA: int = 7712
const PROBABILIDAD_NIEVE_ADOQUIN: float = 0.3
const ANCHO_FAROLITO: int = 16
const ALTO_FAROLITO: int = 36
const ANCHO_ARBOLITO: int = 24
const ALTO_ARBOLITO: int = 32
const ANCHO_LAZO: int = 14
const ALTO_LAZO: int = 12
const ANCHO_GUIRNALDA: int = 32
const ALTO_GUIRNALDA: int = 12
const ONDAS_GUIRNALDA: float = 2.0
const CAIDA_GUIRNALDA: float = 2.5
const ANCHO_VELITA: int = 12
const ALTO_VELITA: int = 20
const CUADROS_VELITA: int = 3
## Pisos del arbolito: cima, base y ancho máximo.
const PISOS_ARBOLITO: Array[Vector3i] = [Vector3i(6, 14, 10), Vector3i(11, 21, 16), Vector3i(16, 27, 22)]
const ADORNOS_ARBOLITO: Array[Vector2i] = [
	Vector2i(10, 18), Vector2i(15, 23), Vector2i(8, 24), Vector2i(14, 15)
]


func _init() -> void:
	_guardar(_adoquin_nevado(), "adoquin_nevado.png")
	_guardar(_hoja_farolitos(), "farolito_hoja.png")
	_guardar(_arbolito(), "arbolito_navidad.png")
	_guardar(_lazo(), "lazo_navidad.png")
	_guardar(_guirnalda(), "guirnalda_camino.png")
	_guardar(_hoja_velitas(), "velita_hoja.png")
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


## Adoquines en hileras alternadas (se repite sin costuras) con nieve sobre algunas piedras.
func _adoquin_nevado() -> Image:
	var imagen := _nueva(LADO_ADOQUIN, LADO_ADOQUIN)
	imagen.fill(ADOQUIN_JUNTA)
	var azar := RandomNumberGenerator.new()
	azar.seed = SEMILLA
	for fila: int in LADO_ADOQUIN / ALTO_FILA:
		var desfase: int = (fila % 2) * (ANCHO_PIEDRA / 2)
		for piedra: int in LADO_ADOQUIN / ANCHO_PIEDRA:
			var con_nieve: bool = azar.randf() < PROBABILIDAD_NIEVE_ADOQUIN
			_piedra(imagen, piedra * ANCHO_PIEDRA + desfase, fila * ALTO_FILA, con_nieve)
	return imagen


func _piedra(imagen: Image, x0: int, y0: int, con_nieve: bool) -> void:
	for j: int in range(1, ALTO_FILA - 1):
		for i: int in range(1, ANCHO_PIEDRA - 1):
			var color: Color = ADOQUIN_CLARO if j == 1 else ADOQUIN_BASE
			if con_nieve and j <= 3:
				color = NIEVE if j < 3 else NIEVE_SOMBRA
			_p(imagen, (x0 + i) % LADO_ADOQUIN, y0 + j, color)


func _hoja_farolitos() -> Image:
	var hoja := _nueva(ANCHO_FAROLITO * COLORES.size(), ALTO_FAROLITO)
	for indice: int in COLORES.size():
		var cuadro := _nueva(ANCHO_FAROLITO, ALTO_FAROLITO)
		_farolito(cuadro, COLORES[indice])
		_contornear(cuadro)
		_pegar(hoja, cuadro, indice)
	return hoja


## Poste de madera con un farolito de papel colgado de un brazo, nieve en el casquete.
func _farolito(imagen: Image, color: Color) -> void:
	_rect(imagen, 7, 14, 2, 22, TRONCO)
	_rect(imagen, 8, 14, 1, 22, TRONCO_OSCURO)
	_rect(imagen, 6, 33, 4, 3, TRONCO_OSCURO)
	_rect(imagen, 4, 2, 8, 1, TRONCO_OSCURO)
	_rect(imagen, 3, 3, 10, 2, NIEVE)
	_rect(imagen, 3, 5, 10, 8, color)
	_rect(imagen, 6, 5, 4, 8, color.lightened(0.55))
	_rect(imagen, 3, 5, 1, 8, color.darkened(0.3))
	_rect(imagen, 12, 5, 1, 8, color.darkened(0.3))
	_rect(imagen, 4, 13, 8, 1, TRONCO_OSCURO)
	_rect(imagen, 7, 14, 2, 1, ORO)


func _arbolito() -> Image:
	var imagen := _nueva(ANCHO_ARBOLITO, ALTO_ARBOLITO)
	_rect(imagen, 10, 27, 4, 4, TRONCO)
	_rect(imagen, 13, 27, 1, 4, TRONCO_OSCURO)
	for piso: Vector3i in PISOS_ARBOLITO:
		_piso(imagen, piso)
	for indice: int in ADORNOS_ARBOLITO.size():
		var punto: Vector2i = ADORNOS_ARBOLITO[indice]
		_rect(imagen, punto.x, punto.y, 2, 2, COLORES[indice % COLORES.size()])
	_rect(imagen, 11, 2, 2, 3, ORO)
	_contornear(imagen)
	return imagen


func _piso(imagen: Image, piso: Vector3i) -> void:
	var alto: int = piso.y - piso.x
	for j: int in alto + 1:
		var medio: int = 1 + roundi(float(piso.z) / 2.0 * float(j) / float(alto))
		for i: int in range(-medio, medio + 1):
			var color: Color = ABETO_CLARO if j % 3 == 0 else ABETO
			if i > medio - 2:
				color = ABETO_OSCURO
			if j == 0 or (j < 3 and abs(i) < medio - 1):
				color = NIEVE
			_p(imagen, 12 + i, piso.x + j, color)


func _lazo() -> Image:
	var imagen := _nueva(ANCHO_LAZO, ALTO_LAZO)
	_rect(imagen, 1, 1, 5, 6, ROJO)
	_rect(imagen, 8, 1, 5, 6, ROJO)
	_rect(imagen, 2, 4, 4, 2, ROJO_SOMBRA)
	_rect(imagen, 8, 4, 4, 2, ROJO_SOMBRA)
	_rect(imagen, 6, 3, 2, 3, ORO)
	_rect(imagen, 4, 7, 2, 4, ROJO)
	_rect(imagen, 8, 7, 2, 4, ROJO)
	_contornear(imagen)
	return imagen


func _caida_guirnalda(x: int) -> int:
	var fase: float = TAU * ONDAS_GUIRNALDA * float(x) / float(ANCHO_GUIRNALDA)
	return 2 + roundi(CAIDA_GUIRNALDA * (1.0 - cos(fase)))


## Guirnalda de pino que cuelga en ondas (se repite horizontalmente) con bombillas de color.
func _guirnalda() -> Image:
	var imagen := _nueva(ANCHO_GUIRNALDA, ALTO_GUIRNALDA)
	for x: int in ANCHO_GUIRNALDA:
		var y: int = _caida_guirnalda(x)
		_p(imagen, x, y, ABETO_CLARO)
		_p(imagen, x, y + 1, ABETO)
		_p(imagen, x, y + 2, ABETO_OSCURO)
	for indice: int in COLORES.size():
		var x: int = indice * (ANCHO_GUIRNALDA / COLORES.size()) + 4
		_rect(imagen, x, _caida_guirnalda(x) + 3, 2, 2, COLORES[indice])
		_p(imagen, x, _caida_guirnalda(x) + 3, COLORES[indice].lightened(0.55))
	return imagen


func _hoja_velitas() -> Image:
	var hoja := _nueva(ANCHO_VELITA * COLORES.size() * CUADROS_VELITA, ALTO_VELITA)
	for color: int in COLORES.size():
		for cuadro: int in CUADROS_VELITA:
			var imagen := _nueva(ANCHO_VELITA, ALTO_VELITA)
			_velita(imagen, COLORES[color], cuadro)
			_pegar(hoja, imagen, color * CUADROS_VELITA + cuadro)
	return hoja


## Cuadro 0: apagada. Cuadros 1 y 2: encendida, con la llama inclinada a un lado u otro.
func _velita(imagen: Image, color: Color, cuadro: int) -> void:
	_rect(imagen, 4, 6, 4, 6, CERA)
	_rect(imagen, 7, 6, 1, 6, CERA_SOMBRA)
	_rect(imagen, 5, 5, 2, 1, MECHA)
	_vaso(imagen, color)
	if cuadro > 0:
		_llama(imagen, 1 if cuadro == 1 else -1)
	_contornear(imagen)


func _vaso(imagen: Image, color: Color) -> void:
	_rect(imagen, 2, 11, 8, 8, color)
	_rect(imagen, 4, 12, 2, 6, color.lightened(0.45))
	_rect(imagen, 8, 11, 2, 8, color.darkened(0.3))
	_rect(imagen, 2, 11, 8, 1, color.darkened(0.15))
	_rect(imagen, 3, 18, 6, 1, color.darkened(0.4))


func _llama(imagen: Image, inclinacion: int) -> void:
	_rect(imagen, 5, 2, 2, 3, LLAMA_BORDE)
	_p(imagen, 5 + inclinacion, 1, LLAMA_BORDE)
	_rect(imagen, 5, 3, 2, 2, LLAMA_NUCLEO)
	_p(imagen, 5 + inclinacion, 2, LLAMA_NUCLEO)
