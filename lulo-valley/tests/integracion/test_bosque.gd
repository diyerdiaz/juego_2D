extends GutTest

const ARBOL: PackedScene = preload("res://scenes/objetos/arbol.tscn")
const ARBUSTO: PackedScene = preload("res://scenes/objetos/arbusto.tscn")
const ROCA: PackedScene = preload("res://scenes/objetos/roca.tscn")
const AREA: Rect2i = Rect2i(0, 0, 20, 12)
const TRAMO_SENDERO: Rect2i = Rect2i(8, 0, 2, 12)
const CAPA_MUROS: int = 1


func _sendero() -> Sendero:
	var sendero := Sendero.new()
	var tramos: Array[Rect2i] = [TRAMO_SENDERO]
	sendero.tramos = tramos
	add_child_autofree(sendero)
	return sendero


func _bosque(semilla: int, sendero: Sendero) -> Bosque:
	var bosque := Bosque.new()
	bosque.area = AREA
	bosque.semilla = semilla
	bosque.densidad = 0.2
	bosque.sendero = sendero
	bosque.margen_sendero = 1
	bosque.escena_arbol = ARBOL
	bosque.escena_arbusto = ARBUSTO
	bosque.escena_roca = ROCA
	add_child_autofree(bosque)
	return bosque


func _posiciones(bosque: Bosque) -> Array[Vector2]:
	var posiciones: Array[Vector2] = []
	for hijo: Node in bosque.get_children():
		posiciones.append((hijo as Node2D).position)
	return posiciones


func test_la_misma_semilla_reproduce_el_mismo_bosque() -> void:
	var sendero := _sendero()
	assert_eq(_posiciones(_bosque(3, sendero)), _posiciones(_bosque(3, sendero)))


func test_otra_semilla_da_otro_bosque() -> void:
	var sendero := _sendero()
	assert_ne(_posiciones(_bosque(3, sendero)), _posiciones(_bosque(4, sendero)))


func test_crea_un_nodo_por_colocacion() -> void:
	var bosque := _bosque(3, _sendero())
	assert_gt(bosque.colocaciones.size(), 0)
	assert_eq(bosque.get_child_count(), bosque.colocaciones.size())


func test_respeta_el_area_y_deja_libre_el_sendero_con_su_margen() -> void:
	var bosque := _bosque(3, _sendero())
	var libre: Rect2i = TRAMO_SENDERO.grow(1)
	for colocacion: ColocacionBosque in bosque.colocaciones:
		assert_true(AREA.has_point(colocacion.baldosa))
		assert_false(libre.has_point(colocacion.baldosa), str(colocacion.baldosa))


func test_los_elementos_bloquean_en_la_capa_de_muros() -> void:
	var bosque := _bosque(3, _sendero())
	for hijo: Node in bosque.get_children():
		assert_eq((hijo as CollisionObject2D).collision_layer, CAPA_MUROS)


func test_el_arbol_solo_colisiona_en_el_tronco() -> void:
	var arbol := ARBOL.instantiate() as Decorado
	add_child_autofree(arbol)
	var forma := arbol.get_node("CollisionShape2D") as CollisionShape2D
	var tamano: Vector2 = (forma.shape as RectangleShape2D).size
	assert_lt(tamano.x, 16.0, "el tronco es angosto")
	assert_lt(tamano.y, 16.0, "la copa no bloquea")


func test_aplicar_variante_cambia_la_textura_del_arbol() -> void:
	var arbol := ARBOL.instantiate() as Decorado
	add_child_autofree(arbol)
	var sprite := arbol.get_node("Sprite2D") as Sprite2D
	arbol.aplicar_variante(0)
	var primera: Texture2D = sprite.texture
	arbol.aplicar_variante(1)
	assert_ne(sprite.texture, primera)


func test_los_arboles_fijos_aparecen_en_su_baldosa() -> void:
	var bosque := Bosque.new()
	bosque.area = AREA
	bosque.densidad = 0.0
	var fijos: Array[Vector2i] = [Vector2i(4, 4)]
	bosque.arboles_fijos = fijos
	bosque.escena_arbol = ARBOL
	bosque.escena_arbusto = ARBUSTO
	bosque.escena_roca = ROCA
	add_child_autofree(bosque)
	assert_eq(bosque.get_child_count(), 1)
	assert_eq((bosque.get_child(0) as Node2D).position, MedidasMundo.centro_de(Vector2i(4, 4)))
