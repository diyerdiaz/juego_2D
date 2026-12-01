extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/granja.tscn")


func test_la_granja_conecta_jugador_y_hud() -> void:
	var granja := ESCENA.instantiate() as Node2D
	add_child_autofree(granja)
	var jugador := granja.get_node("Jugador") as Jugador
	var etiqueta := granja.get_node("HUD/EtiquetaHerramienta") as Label
	assert_string_contains(etiqueta.text, "Azada")
	jugador.seleccionar_herramienta(2)
	assert_string_contains(etiqueta.text, "Regadera")
