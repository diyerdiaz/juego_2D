extends GutTest

const ESCENA: PackedScene = preload("res://scenes/agricultura/campo_cultivo.tscn")


func _crear_campo(columnas: int, filas: int) -> Node2D:
	var campo := ESCENA.instantiate() as Node2D
	campo.set("columnas", columnas)
	campo.set("filas", filas)
	add_child_autofree(campo)
	return campo


func _parcelas(campo: Node2D) -> Array[ParcelaVista]:
	var resultado: Array[ParcelaVista] = []
	for hijo in campo.get_children():
		if hijo is ParcelaVista:
			resultado.append(hijo as ParcelaVista)
	return resultado


func test_por_defecto_crea_6_por_4() -> void:
	var campo := ESCENA.instantiate() as Node2D
	add_child_autofree(campo)
	assert_eq(_parcelas(campo).size(), 24)


func test_respeta_columnas_y_filas() -> void:
	var campo := _crear_campo(3, 2)
	assert_eq(_parcelas(campo).size(), 6)


func test_las_parcelas_forman_una_rejilla_de_32_px() -> void:
	var campo := _crear_campo(2, 2)
	var posiciones: Array[Vector2] = []
	for vista in _parcelas(campo):
		posiciones.append(vista.position)
	assert_has(posiciones, Vector2(16, 16))
	assert_has(posiciones, Vector2(48, 16))
	assert_has(posiciones, Vector2(16, 48))
	assert_has(posiciones, Vector2(48, 48))


func test_cada_parcela_tiene_su_propio_estado() -> void:
	var campo := _crear_campo(2, 1)
	var vistas := _parcelas(campo)
	vistas[0].recibir_herramienta(Azada.new())
	assert_eq(vistas[0].parcela.suelo, Parcela.Suelo.PREPARADA)
	assert_eq(vistas[1].parcela.suelo, Parcela.Suelo.SIN_PREPARAR)


func test_el_dia_cambiado_avanza_las_parcelas_regadas() -> void:
	var campo := _crear_campo(2, 1)
	var lulo := load("res://datos/cultivos/lulo.tres") as DatosCultivo
	var vistas := _parcelas(campo)
	for vista in vistas:
		vista.recibir_herramienta(Azada.new())
		vista.recibir_herramienta(BolsaSemillas.new(lulo, InventarioDePrueba.con_semillas()))
	vistas[0].recibir_herramienta(Regadera.new())
	BusEventos.dia_cambiado.emit()
	assert_gt(vistas[0].parcela.planta.edad_dias, 0)
	assert_eq(vistas[0].parcela.planta.salud, lulo.reglas_salud.salud_maxima)
	assert_eq(vistas[1].parcela.planta.indice_etapa, 0)
	assert_eq(vistas[1].parcela.planta.dias_en_etapa, 0)
	assert_lt(vistas[1].parcela.planta.salud, vistas[0].parcela.planta.salud)
