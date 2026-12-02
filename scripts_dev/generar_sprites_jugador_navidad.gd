extends "generar_sprites_jugador.gd"
## Genera la hoja del jugador con ropa navideña (gorro de Papá Noel, saco rojo y verde, bufanda).
## Reutiliza todo el dibujo del generador base y solo añade las prendas mediante sus ganchos.
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_jugador_navidad.gd
## Luego: godot --headless --path lulo-valley --import

const RUTA_HOJA_NAVIDAD: String = "res://assets/sprites/jugador/jugador_navidad_hoja.png"
const RUTA_FRAMES_NAVIDAD: String = "res://assets/sprites/jugador/jugador_navidad_frames.tres"
const ROJO := Color("c8281e")
const ROJO_SOMBRA := Color("9a1f17")
const BLANCO := Color("f4f4f4")
const VERDE := Color("2f8f4e")


func _ruta_hoja() -> String:
	return RUTA_HOJA_NAVIDAD


func _ruta_frames() -> String:
	return RUTA_FRAMES_NAVIDAD


func _vestir_frontal(imagen: Image, pose: Dictionary, espalda: bool) -> void:
	var dy: int = pose["dy"] as int
	_saco(imagen, 10, 12, dy)
	if not espalda:
		_copos(imagen, dy)
	_rect(imagen, 10, 13 + dy, 12, 2, VERDE)
	if not espalda:
		_rect(imagen, 18, 15 + dy, 3, 5, VERDE)
		_rect(imagen, 18, 19 + dy, 3, 1, BLANCO)
	_gorro(imagen, dy, 9)


func _vestir_lateral(imagen: Image, pose: Dictionary) -> void:
	var dy: int = pose["dy"] as int
	_saco(imagen, 12, 9, dy)
	_rect(imagen, 11, 13 + dy, 10, 2, VERDE)
	_rect(imagen, 19, 15 + dy, 3, 5, VERDE)
	_rect(imagen, 19, 19 + dy, 3, 1, BLANCO)
	_gorro(imagen, dy, 8)


## Tiñe la camisa de rojo (mangas incluidas) y pinta la franja verde solo sobre el torso.
func _saco(imagen: Image, x: int, ancho: int, dy: int) -> void:
	_cambiar_color(imagen, CAMISA, ROJO)
	_cambiar_color(imagen, CAMISA_SOMBRA, ROJO_SOMBRA)
	for px: int in range(x, x + ancho):
		for py: int in [19 + dy, 20 + dy]:
			if imagen.get_pixel(px, py).is_equal_approx(ROJO):
				imagen.set_pixel(px, py, VERDE)


func _copos(imagen: Image, dy: int) -> void:
	var cruz: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2)
	]
	for origen: Vector2i in [Vector2i(11, 16), Vector2i(17, 17)]:
		for celda: Vector2i in cruz:
			var punto: Vector2i = origen + celda
			if imagen.get_pixel(punto.x, punto.y + dy).is_equal_approx(ROJO):
				imagen.set_pixel(punto.x, punto.y + dy, BLANCO)


## Gorro rojo que cubre el sombrero, con ala blanca, punta caída y pompón; sube con la cabeza.
func _gorro(imagen: Image, dy: int, x_ala: int) -> void:
	_rect(imagen, 12, 2 + dy, 8, 4, ROJO)
	_rect(imagen, x_ala, 5 + dy, 14, 1, ROJO)
	_rect(imagen, x_ala, 6 + dy, 14, 2, BLANCO)
	_rect(imagen, 20, 3 + dy, 2, 2, ROJO)
	_rect(imagen, 22, 3 + dy, 3, 3, BLANCO)


func _cambiar_color(imagen: Image, de: Color, a: Color) -> void:
	for px: int in LADO:
		for py: int in LADO:
			if imagen.get_pixel(px, py).is_equal_approx(de):
				imagen.set_pixel(px, py, a)
