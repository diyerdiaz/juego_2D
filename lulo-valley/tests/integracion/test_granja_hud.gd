extends GutTest
## Pedido del dueño: en la granja no se ve nada arriba (sin herramienta, contadores ni reloj).

const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	EstadoJuego.nueva_partida()


func test_el_hud_de_la_granja_esta_oculto() -> void:
	var granja := GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	await wait_process_frames(2)
	assert_false((granja.get_node("HUD") as CanvasLayer).visible)
