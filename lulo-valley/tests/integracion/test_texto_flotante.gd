extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/texto_flotante.tscn")


func _crear(duracion: float) -> TextoFlotante:
	var texto := ESCENA.instantiate() as TextoFlotante
	texto.duracion = duracion
	add_child_autofree(texto)
	return texto


func test_muestra_el_texto() -> void:
	var texto := _crear(0.4)
	texto.mostrar("+3 lulo")
	assert_eq(texto.texto(), "+3 lulo")


func test_sube_y_se_desvanece() -> void:
	var texto := _crear(0.4)
	texto.mostrar("+3 lulo")
	assert_eq(texto.modulate.a, 1.0)
	await wait_seconds(0.2)
	assert_lt(texto.position.y, 0.0, "sube")
	assert_lt(texto.modulate.a, 1.0, "se desvanece")


func test_se_elimina_al_terminar() -> void:
	var texto := _crear(0.1)
	texto.mostrar("+1 lulo")
	await wait_for_signal(texto.tree_exited, 2.0)
	assert_false(is_instance_valid(texto))
