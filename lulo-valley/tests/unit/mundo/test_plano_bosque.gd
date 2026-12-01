extends GutTest

const AREA: Rect2i = Rect2i(0, 0, 24, 16)
const SENDERO: Rect2i = Rect2i(10, 0, 3, 16)
const DENSIDAD: float = 0.2
const SEMILLA: int = 7
const FIJO: Vector2i = Vector2i(5, 5)


func _plano(semilla: int) -> PlanoBosque:
	var plano := PlanoBosque.new(AREA, semilla)
	plano.densidad = DENSIDAD
	var exclusiones: Array[Rect2i] = [SENDERO]
	plano.exclusiones = exclusiones
	return plano


func _firma(colocaciones: Array[ColocacionBosque]) -> Array[String]:
	var firma: Array[String] = []
	for colocacion: ColocacionBosque in colocaciones:
		firma.append("%d:%s:%d" % [colocacion.tipo, colocacion.baldosa, colocacion.variante])
	return firma


func _de_tipo(
	colocaciones: Array[ColocacionBosque], tipo: ColocacionBosque.Tipo
) -> Array[Vector2i]:
	var baldosas: Array[Vector2i] = []
	for colocacion: ColocacionBosque in colocaciones:
		if colocacion.tipo == tipo:
			baldosas.append(colocacion.baldosa)
	return baldosas


func _chebyshev(a: Vector2i, b: Vector2i) -> int:
	var distancia: Vector2i = (a - b).abs()
	return maxi(distancia.x, distancia.y)


func test_con_la_misma_semilla_el_resultado_es_identico() -> void:
	assert_eq(_firma(_plano(SEMILLA).generar()), _firma(_plano(SEMILLA).generar()))


func test_con_otra_semilla_el_resultado_cambia() -> void:
	assert_ne(_firma(_plano(SEMILLA).generar()), _firma(_plano(SEMILLA + 1).generar()))


func test_la_densidad_fija_la_cantidad_de_elementos() -> void:
	var libres: int = AREA.get_area() - SENDERO.get_area()
	var cantidad: int = _plano(SEMILLA).generar().size()
	assert_gt(cantidad, 0)
	assert_lte(cantidad, int(libres * DENSIDAD))
	assert_gte(cantidad, int(libres * DENSIDAD * 0.8), "casi todos caben")


func test_densidad_cero_no_coloca_nada() -> void:
	var plano := _plano(SEMILLA)
	plano.densidad = 0.0
	assert_eq(plano.generar().size(), 0)


func test_todo_queda_dentro_del_area_y_fuera_de_las_exclusiones() -> void:
	for colocacion: ColocacionBosque in _plano(SEMILLA).generar():
		assert_true(AREA.has_point(colocacion.baldosa), str(colocacion.baldosa))
		assert_false(SENDERO.has_point(colocacion.baldosa), "no bloquea el sendero")


func test_dos_elementos_nunca_comparten_baldosa() -> void:
	var vistas: Dictionary = {}
	for colocacion: ColocacionBosque in _plano(SEMILLA).generar():
		assert_false(vistas.has(colocacion.baldosa), str(colocacion.baldosa))
		vistas[colocacion.baldosa] = true


func test_los_arboles_respetan_la_separacion_minima() -> void:
	var arboles: Array[Vector2i] = _de_tipo(_plano(SEMILLA).generar(), ColocacionBosque.Tipo.ARBOL)
	assert_gt(arboles.size(), 1)
	for i in arboles.size():
		for j in range(i + 1, arboles.size()):
			assert_gte(_chebyshev(arboles[i], arboles[j]), PlanoBosque.SEPARACION_POR_DEFECTO)


func test_los_arboles_fijos_se_colocan_primero() -> void:
	var plano := _plano(SEMILLA)
	var fijos: Array[Vector2i] = [FIJO]
	plano.fijos = fijos
	var colocaciones: Array[ColocacionBosque] = plano.generar()
	assert_eq(colocaciones[0].baldosa, FIJO)
	assert_eq(colocaciones[0].tipo, ColocacionBosque.Tipo.ARBOL)


func test_ningun_otro_arbol_se_pega_a_un_fijo() -> void:
	var plano := _plano(SEMILLA)
	var fijos: Array[Vector2i] = [FIJO]
	plano.fijos = fijos
	for baldosa: Vector2i in _de_tipo(plano.generar(), ColocacionBosque.Tipo.ARBOL):
		if baldosa != FIJO:
			assert_gte(_chebyshev(baldosa, FIJO), PlanoBosque.SEPARACION_POR_DEFECTO)


func test_hay_arboles_arbustos_y_rocas_y_variantes_validas() -> void:
	var colocaciones: Array[ColocacionBosque] = _plano(SEMILLA).generar()
	for tipo: ColocacionBosque.Tipo in ColocacionBosque.Tipo.values():
		assert_gt(_de_tipo(colocaciones, tipo).size(), 0, "falta el tipo %d" % tipo)
	for colocacion: ColocacionBosque in colocaciones:
		assert_between(colocacion.variante, 0, PlanoBosque.VARIANTES_POR_DEFECTO - 1)
