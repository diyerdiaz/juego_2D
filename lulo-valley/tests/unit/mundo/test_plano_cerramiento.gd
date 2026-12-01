extends GutTest

const AREA: Rect2i = Rect2i(-3, -2, 8, 6)


func _plano(lado: PlanoCerramiento.Lado, inicio: int, ancho: int) -> PlanoCerramiento:
	return PlanoCerramiento.new(AREA, lado, inicio, ancho)


func _baldosas(tramos: Array[TramoCerca]) -> Array[Vector2i]:
	var resultado: Array[Vector2i] = []
	for tramo: TramoCerca in tramos:
		resultado.append(tramo.baldosa)
	return resultado


func test_el_perimetro_menos_el_porton_da_la_cantidad_de_tramos() -> void:
	var plano := _plano(PlanoCerramiento.Lado.ABAJO, 1, 2)
	var perimetro: int = 2 * (AREA.size.x + AREA.size.y) - 4
	assert_eq(plano.tramos().size(), perimetro - 2)


func test_sin_porton_se_cierra_todo_el_perimetro() -> void:
	var plano := _plano(PlanoCerramiento.Lado.ABAJO, 1, 0)
	assert_eq(plano.tramos().size(), 2 * (AREA.size.x + AREA.size.y) - 4)


func test_el_porton_deja_un_hueco_en_el_lado_elegido() -> void:
	var plano := _plano(PlanoCerramiento.Lado.DERECHA, 1, 2)
	var porton: Array[Vector2i] = plano.baldosas_porton()
	var columna: int = AREA.end.x - 1
	var esperado: Array[Vector2i] = [
		Vector2i(columna, AREA.position.y + 2), Vector2i(columna, AREA.position.y + 3)
	]
	assert_eq(porton, esperado)
	var baldosas: Array[Vector2i] = _baldosas(plano.tramos())
	for hueco: Vector2i in porton:
		assert_false(baldosas.has(hueco), "el portón no lleva cerca")


func test_las_cuatro_esquinas_son_esquinas_con_su_orientacion() -> void:
	var esquinas: Dictionary[Vector2i, Vector2i] = {}
	for tramo: TramoCerca in _plano(PlanoCerramiento.Lado.ABAJO, 1, 2).tramos():
		if tramo.tipo == TramoCerca.Tipo.ESQUINA:
			esquinas[tramo.baldosa] = Vector2i(int(tramo.voltear_h), int(tramo.voltear_v))
	assert_eq(esquinas.size(), 4)
	assert_eq(esquinas[AREA.position], Vector2i(0, 0))
	assert_eq(esquinas[Vector2i(AREA.end.x - 1, AREA.position.y)], Vector2i(1, 0))
	assert_eq(esquinas[Vector2i(AREA.position.x, AREA.end.y - 1)], Vector2i(0, 1))
	assert_eq(esquinas[AREA.end - Vector2i.ONE], Vector2i(1, 1))


func test_los_lados_horizontales_y_verticales_usan_su_tipo() -> void:
	for tramo: TramoCerca in _plano(PlanoCerramiento.Lado.ABAJO, 1, 2).tramos():
		var en_vertical: bool = tramo.baldosa.x in [AREA.position.x, AREA.end.x - 1]
		var en_horizontal: bool = tramo.baldosa.y in [AREA.position.y, AREA.end.y - 1]
		if en_vertical and en_horizontal:
			assert_eq(tramo.tipo, TramoCerca.Tipo.ESQUINA)
		elif en_vertical:
			assert_eq(tramo.tipo, TramoCerca.Tipo.VERTICAL)
		else:
			assert_eq(tramo.tipo, TramoCerca.Tipo.HORIZONTAL)


func test_ninguna_baldosa_se_repite() -> void:
	var baldosas: Array[Vector2i] = _baldosas(_plano(PlanoCerramiento.Lado.ARRIBA, 0, 2).tramos())
	var unicas: Dictionary = {}
	for baldosa: Vector2i in baldosas:
		unicas[baldosa] = true
	assert_eq(unicas.size(), baldosas.size())


func test_el_porton_en_horizontal_cuenta_desde_la_izquierda() -> void:
	var plano := _plano(PlanoCerramiento.Lado.ABAJO, 2, 2)
	var fila: int = AREA.end.y - 1
	var esperado: Array[Vector2i] = [
		Vector2i(AREA.position.x + 3, fila), Vector2i(AREA.position.x + 4, fila)
	]
	assert_eq(plano.baldosas_porton(), esperado)


func _es_esquina(baldosa: Vector2i) -> bool:
	var en_columna: bool = baldosa.x in [AREA.position.x, AREA.end.x - 1]
	var en_fila: bool = baldosa.y in [AREA.position.y, AREA.end.y - 1]
	return en_columna and en_fila


func _comprobar_porton_valido(lado: PlanoCerramiento.Lado, inicio: int, ancho: int) -> void:
	var porton: Array[Vector2i] = _plano(lado, inicio, ancho).baldosas_porton()
	assert_gt(porton.size(), 0, "queda algún hueco")
	for baldosa: Vector2i in porton:
		assert_false(_es_esquina(baldosa), "no pisa una esquina %s" % baldosa)
		assert_true(AREA.has_point(baldosa))


func test_un_porton_que_se_sale_del_lado_se_recorta_sin_pisar_esquinas() -> void:
	for lado: PlanoCerramiento.Lado in PlanoCerramiento.Lado.values():
		_comprobar_porton_valido(lado, 100, 2)
		_comprobar_porton_valido(lado, -5, 2)
		_comprobar_porton_valido(lado, 0, 99)


func test_un_porton_valido_no_cambia_al_recortar() -> void:
	var porton: Array[Vector2i] = _plano(PlanoCerramiento.Lado.ABAJO, 1, 2).baldosas_porton()
	var fila: int = AREA.end.y - 1
	assert_eq(porton, [Vector2i(AREA.position.x + 2, fila), Vector2i(AREA.position.x + 3, fila)])
