extends "generar_sprites_caballo.gd"
## Genera la hoja del caballo con el jinete vestido de Navidad (gorro, saco rojo y verde, bufanda).
## El caballo sin jinete no cambia. Reutiliza el dibujo del generador base y las prendas de
## `ropa_navidena.gd` (las mismas que el jugador a pie) mediante los ganchos `_vestir_jinete_*`.
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_caballo_navidad.gd
## Luego: godot --headless --path lulo-valley --import

const Ropa := preload("ropa_navidena.gd")
const RUTA_HOJA_NAVIDAD: String = "res://assets/sprites/caballo/caballo_navidad_hoja.png"
const RUTA_FRAMES_NAVIDAD: String = "res://assets/sprites/caballo/caballo_navidad_frames.tres"
const ALTO_COPA_FRONTAL: int = 3


func _ruta_hoja() -> String:
	return RUTA_HOJA_NAVIDAD


func _ruta_frames() -> String:
	return RUTA_FRAMES_NAVIDAD


func _vestir_jinete_frontal(imagen: Image, dy: int, espalda: bool) -> void:
	Ropa.saco(imagen, 25, 14, 15 + dy)
	if not espalda:
		Ropa.copos(imagen, [Vector2i(26, 12 + dy), Vector2i(32, 13 + dy)] as Array[Vector2i])
	Ropa.bufanda(imagen, 25, 14, 10 + dy)
	if not espalda:
		Ropa.cola_bufanda(imagen, 35, 12 + dy)
	Ropa.gorro(imagen, Vector2i(27, 4 + dy), 25, ALTO_COPA_FRONTAL)


func _vestir_jinete_lateral(imagen: Image, dy: int) -> void:
	Ropa.saco(imagen, 27, 8, 20 + dy)
	Ropa.bufanda(imagen, 26, 10, 13 + dy)
	Ropa.cola_bufanda(imagen, 33, 15 + dy)
	Ropa.gorro(imagen, Vector2i(26, 8 + dy), 23)
