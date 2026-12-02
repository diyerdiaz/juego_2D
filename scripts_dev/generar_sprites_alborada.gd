extends SceneTree
## Genera el arte propio (pixel art) del reto de la alborada en res://assets/sprites/alborada/:
## la botella de cerveza (10x20) y la mesa de la casa, sin botellas (48x32). Uso:
##   godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_alborada.gd
## Luego: godot --headless --path lulo-valley --import  (crea los .import)

const CARPETA: String = "res://assets/sprites/alborada/"
const T := Color(0, 0, 0, 0)
const CONTORNO := Color("2a1d12")
const VIDRIO := Color("6a3d12")
const VIDRIO_CLARO := Color("9a6a2a")
const ETIQUETA := Color("f0d476")
const ETIQUETA_ROJA := Color("c8402f")
const CHAPA := Color("e8c548")
const ESPUMA := Color("f4f0e6")
const MESA_TAPA := Color("a8723c")
const MESA_TAPA_CLARA := Color("c28a4c")
const MESA_BORDE := Color("6a4424")
const MADERA_OSCURA := Color("5a3a22")
const ANCHO_BOTELLA: int = 10
const ALTO_BOTELLA: int = 20
const ANCHO_MESA: int = 48
const ALTO_MESA: int = 32


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(CARPETA)
	_guardar(_botella(), "cerveza.png")
	_guardar(_mesa(), "mesa_casa.png")
	quit()


func _guardar(imagen: Image, nombre: String) -> void:
	print(nombre, ": ", error_string(imagen.save_png(CARPETA + nombre)))


func _botella() -> Image:
	var imagen := Image.create(ANCHO_BOTELLA, ALTO_BOTELLA, false, Image.FORMAT_RGBA8)
	imagen.fill(T)
	_rect(imagen, 3, 1, 4, 1, CHAPA)
	_rect(imagen, 3, 2, 4, 1, ESPUMA)
	_rect(imagen, 4, 3, 2, 5, VIDRIO)
	_rect(imagen, 2, 8, 6, 10, VIDRIO)
	_rect(imagen, 2, 8, 1, 10, VIDRIO_CLARO)
	_rect(imagen, 2, 11, 6, 4, ETIQUETA)
	_rect(imagen, 2, 12, 6, 1, ETIQUETA_ROJA)
	_rect(imagen, 2, 17, 6, 1, CONTORNO)
	_contornear(imagen)
	return imagen


func _mesa() -> Image:
	var imagen := Image.create(ANCHO_MESA, ALTO_MESA, false, Image.FORMAT_RGBA8)
	imagen.fill(T)
	_rect(imagen, 21, 20, 6, 10, MADERA_OSCURA)
	_rect(imagen, 15, 29, 18, 2, MADERA_OSCURA)
	_rect(imagen, 4, 14, 40, 8, MESA_TAPA)
	_rect(imagen, 8, 12, 32, 2, MESA_TAPA)
	_rect(imagen, 8, 22, 32, 1, MESA_BORDE)
	_rect(imagen, 4, 21, 40, 1, MESA_BORDE)
	_rect(imagen, 8, 12, 32, 1, MESA_TAPA_CLARA)
	_contornear(imagen)
	return imagen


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
	for delta: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var vecino: Vector2i = Vector2i(x, y) + delta
		var dentro: bool = (
			vecino.x >= 0
			and vecino.y >= 0
			and vecino.x < imagen.get_width()
			and vecino.y < imagen.get_height()
		)
		if dentro and copia_alfa(imagen, vecino) > 0.0:
			return true
	return false


func copia_alfa(imagen: Image, punto: Vector2i) -> float:
	return imagen.get_pixelv(punto).a
