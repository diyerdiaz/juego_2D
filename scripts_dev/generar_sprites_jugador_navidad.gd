extends "generar_sprites_jugador.gd"
## Genera la hoja del jugador con ropa navideña (gorro de Papá Noel, saco rojo y verde, bufanda).
## Reutiliza todo el dibujo del generador base y solo añade las prendas mediante sus ganchos;
## las prendas viven en `ropa_navidena.gd`, compartido con el jinete del caballo.
## Uso: godot --headless --path lulo-valley -s ../scripts_dev/generar_sprites_jugador_navidad.gd
## Luego: godot --headless --path lulo-valley --import

const Ropa := preload("ropa_navidena.gd")
const RUTA_HOJA_NAVIDAD: String = "res://assets/sprites/jugador/jugador_navidad_hoja.png"
const RUTA_FRAMES_NAVIDAD: String = "res://assets/sprites/jugador/jugador_navidad_frames.tres"


func _ruta_hoja() -> String:
	return RUTA_HOJA_NAVIDAD


func _ruta_frames() -> String:
	return RUTA_FRAMES_NAVIDAD


func _vestir_frontal(imagen: Image, pose: Dictionary, espalda: bool) -> void:
	var dy: int = pose["dy"] as int
	Ropa.saco(imagen, 10, 12, 19 + dy)
	if not espalda:
		Ropa.copos(imagen, [Vector2i(11, 16 + dy), Vector2i(17, 17 + dy)] as Array[Vector2i])
	Ropa.bufanda(imagen, 10, 12, 13 + dy)
	if not espalda:
		Ropa.cola_bufanda(imagen, 18, 15 + dy)
	Ropa.gorro(imagen, Vector2i(11, 8 + dy), 9)


func _vestir_lateral(imagen: Image, pose: Dictionary) -> void:
	var dy: int = pose["dy"] as int
	Ropa.saco(imagen, 12, 9, 19 + dy)
	Ropa.bufanda(imagen, 11, 10, 13 + dy)
	Ropa.cola_bufanda(imagen, 19, 15 + dy)
	Ropa.gorro(imagen, Vector2i(11, 8 + dy), 8)
