extends RefCounted
## Prendas navideñas compartidas por los generadores de sprites (jugador a pie y jinete del
## caballo): paleta y dibujo de gorro, saco, copos y bufanda. Cada generador solo decide
## DÓNDE van, así ambos llevan exactamente la misma ropa.

const ROJO := Color("c8281e")
const ROJO_SOMBRA := Color("9a1f17")
const BLANCO := Color("f4f4f4")
const VERDE := Color("2f8f4e")
const CAMISA := Color("3a6fc4")
const CAMISA_SOMBRA := Color("2d559a")
const CRUZ: Array[Vector2i] = [
	Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(1, 2)
]


static func rect(imagen: Image, area: Rect2i, color: Color) -> void:
	var limite: Rect2i = area.intersection(Rect2i(Vector2i.ZERO, imagen.get_size()))
	for px: int in range(limite.position.x, limite.end.x):
		for py: int in range(limite.position.y, limite.end.y):
			imagen.set_pixel(px, py, color)


static func cambiar_color(imagen: Image, de: Color, a: Color) -> void:
	for px: int in imagen.get_width():
		for py: int in imagen.get_height():
			if imagen.get_pixel(px, py).is_equal_approx(de):
				imagen.set_pixel(px, py, a)


## Tiñe la camisa de rojo (mangas incluidas) y pinta la franja verde (2 filas desde `y_franja`)
## solo sobre el torso, que ocupa las columnas [x, x + ancho).
static func saco(imagen: Image, x: int, ancho: int, y_franja: int) -> void:
	cambiar_color(imagen, CAMISA, ROJO)
	cambiar_color(imagen, CAMISA_SOMBRA, ROJO_SOMBRA)
	for px: int in range(x, x + ancho):
		for py: int in [y_franja, y_franja + 1]:
			if imagen.get_pixel(px, py).is_equal_approx(ROJO):
				imagen.set_pixel(px, py, VERDE)


## Copos blancos (cruces de 3x3) solo donde el saco es rojo.
static func copos(imagen: Image, origenes: Array[Vector2i]) -> void:
	for origen: Vector2i in origenes:
		for celda: Vector2i in CRUZ:
			var punto: Vector2i = origen + celda
			if imagen.get_pixel(punto.x, punto.y).is_equal_approx(ROJO):
				imagen.set_pixel(punto.x, punto.y, BLANCO)


static func bufanda(imagen: Image, x: int, ancho: int, y: int) -> void:
	rect(imagen, Rect2i(x, y, ancho, 2), VERDE)


## Cola de la bufanda: 5 filas verdes, la última blanca (flecos).
static func cola_bufanda(imagen: Image, x: int, y: int) -> void:
	rect(imagen, Rect2i(x, y, 3, 5), VERDE)
	rect(imagen, Rect2i(x, y + 4, 3, 1), BLANCO)


## Gorro rojo que cubre el sombrero, con ala blanca, punta caída y pompón. `cabeza` es la
## esquina superior izquierda de la cabeza; `x_ala` el borde izquierdo del ala (14 de ancho).
static func gorro(imagen: Image, cabeza: Vector2i, x_ala: int, alto_copa: int = 4) -> void:
	var y_ala: int = cabeza.y - 3
	rect(imagen, Rect2i(cabeza.x + 1, y_ala - alto_copa + 1, 8, alto_copa), ROJO)
	rect(imagen, Rect2i(x_ala, y_ala, 14, 1), ROJO)
	rect(imagen, Rect2i(x_ala, y_ala + 1, 14, 2), BLANCO)
	var y_pompon: int = cabeza.y - 1 - alto_copa
	rect(imagen, Rect2i(cabeza.x + 9, y_pompon, 2, 2), ROJO)
	rect(imagen, Rect2i(cabeza.x + 11, y_pompon, 3, 3), BLANCO)
