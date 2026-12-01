extends GutTest

const ESCENA_CERCA: PackedScene = preload("res://scenes/objetos/cerca.tscn")
const AREA: Rect2i = Rect2i(0, 0, 6, 5)
const CAPA_MUROS: int = 1


func _cerramiento() -> Cerramiento:
	var cerramiento := Cerramiento.new()
	cerramiento.area = AREA
	cerramiento.lado_porton = PlanoCerramiento.Lado.ABAJO
	cerramiento.inicio_porton = 1
	cerramiento.ancho_porton = 2
	cerramiento.escena_cerca = ESCENA_CERCA
	add_child_autofree(cerramiento)
	return cerramiento


func _cercas(cerramiento: Cerramiento) -> Array[Cerca]:
	var cercas: Array[Cerca] = []
	for hijo: Node in cerramiento.get_children():
		if hijo is Cerca:
			cercas.append(hijo as Cerca)
	return cercas


func test_la_cerca_es_un_cuerpo_de_32x32_en_la_capa_de_muros() -> void:
	var cerca := ESCENA_CERCA.instantiate() as Cerca
	add_child_autofree(cerca)
	assert_eq(cerca.collision_layer, CAPA_MUROS)
	assert_eq(cerca.collision_mask, 0)
	var forma := cerca.get_node("CollisionShape2D") as CollisionShape2D
	assert_eq((forma.shape as RectangleShape2D).size, Vector2(32, 32))


func test_genera_un_tramo_por_baldosa_del_perimetro_menos_el_porton() -> void:
	var cerramiento := _cerramiento()
	var perimetro: int = 2 * (AREA.size.x + AREA.size.y) - 4
	assert_eq(_cercas(cerramiento).size(), perimetro - 2)
	assert_eq(cerramiento.cantidad_de_tramos(), perimetro - 2)


func test_todos_los_tramos_colisionan_en_la_capa_1() -> void:
	for cerca: Cerca in _cercas(_cerramiento()):
		assert_eq(cerca.collision_layer, CAPA_MUROS)


func test_el_porton_queda_libre_de_cercas() -> void:
	var cerramiento := _cerramiento()
	var centros: Array[Vector2] = []
	for cerca: Cerca in _cercas(cerramiento):
		centros.append(cerca.position)
	for baldosa: Vector2i in cerramiento.baldosas_porton():
		assert_false(centros.has(MedidasMundo.centro_de(baldosa)), str(baldosa))
	assert_eq(cerramiento.baldosas_porton().size(), 2)


func test_el_porton_abierto_se_dibuja_sin_colision() -> void:
	var cerramiento := _cerramiento()
	var portones: Array[Sprite2D] = []
	for hijo: Node in cerramiento.get_children():
		if hijo is Sprite2D:
			portones.append(hijo as Sprite2D)
	assert_eq(portones.size(), 2)
	for hijo: Node in cerramiento.get_children():
		if hijo is Sprite2D:
			assert_eq(hijo.get_child_count(), 0, "el portón no tiene cuerpo")


func test_los_tramos_estan_ordenados_por_profundidad() -> void:
	assert_true(_cerramiento().y_sort_enabled)


func test_consultar_tramos_y_porton_antes_de_entrar_al_arbol_no_falla() -> void:
	var cerramiento := Cerramiento.new()
	cerramiento.area = AREA
	cerramiento.lado_porton = PlanoCerramiento.Lado.ABAJO
	cerramiento.inicio_porton = 1
	cerramiento.ancho_porton = 2
	autofree(cerramiento)
	assert_eq(cerramiento.cantidad_de_tramos(), 2 * (AREA.size.x + AREA.size.y) - 4 - 2)
	assert_eq(cerramiento.baldosas_porton().size(), 2)
