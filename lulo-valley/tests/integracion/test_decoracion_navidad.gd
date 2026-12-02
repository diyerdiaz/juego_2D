extends GutTest

const ESCENA: PackedScene = preload("res://scenes/navidad/decoracion_navidad.tscn")


func before_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.ACTIVADA


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func _decoracion() -> Node2D:
	var decoracion := ESCENA.instantiate() as Node2D
	add_child_autofree(decoracion)
	return decoracion


func test_agrupa_casa_arbol_y_tres_munecos() -> void:
	var decoracion: Node2D = _decoracion()
	assert_not_null(decoracion.get_node("CasaNavidad") as Node2D)
	assert_not_null(decoracion.get_node("ArbolNavidad") as StaticBody2D)
	var munecos: Array[Node] = decoracion.find_children("*", "MunecoNavidad", true, false)
	assert_eq(munecos.size(), 3)


func test_la_capa_de_la_casa_queda_en_el_origen_del_grupo() -> void:
	var casa := _decoracion().get_node("CasaNavidad") as Node2D
	assert_eq(casa.position, Vector2.ZERO)


func test_hay_munecos_de_nieve_y_papa_noel() -> void:
	var variantes: Array[int] = []
	for muneco: Node in _decoracion().find_children("*", "MunecoNavidad", true, false):
		variantes.append((muneco as MunecoNavidad).variante)
	assert_true(variantes.has(MunecoNavidad.Variante.NIEVE))
	assert_true(variantes.has(MunecoNavidad.Variante.PAPA_NOEL))


func test_ningun_elemento_se_superpone_con_otro() -> void:
	var puestos: Array[Vector2] = []
	for hijo: Node in _decoracion().get_children():
		if hijo.name != &"CasaNavidad":
			puestos.append((hijo as Node2D).position)
	for i: int in puestos.size():
		for j: int in range(i + 1, puestos.size()):
			assert_gt(puestos[i].distance_to(puestos[j]), 24.0)


func test_fuera_de_temporada_todo_el_grupo_queda_oculto() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	var decoracion: Node2D = _decoracion()
	for hijo: Node in decoracion.get_children():
		assert_false((hijo as Node2D).visible, "%s debería estar oculto" % hijo.name)
