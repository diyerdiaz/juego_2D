extends BaseTestPlanta


func test_nace_en_la_primera_etapa_sana_y_con_salud_maxima() -> void:
	assert_eq(_planta.cultivo, LULO)
	assert_eq(_planta.edad_dias, 0)
	assert_eq(_planta.indice_etapa, 0)
	assert_eq(_planta.dias_en_etapa, 0)
	assert_eq(_planta.salud, _reglas.salud_maxima)
	assert_eq(_planta.estado, Planta.Estado.SANA)
	assert_eq(_planta.etapa(), LULO.etapas[0])


func test_cada_dia_bien_cuidado_suma_un_dia_de_edad() -> void:
	_cuidar(_planta, 3)
	assert_eq(_planta.edad_dias, 3)


func test_los_dias_parciales_se_acumulan_sin_cambiar_de_etapa() -> void:
	for indice in LULO.etapas.size() - 1:
		var planta := Planta.new(LULO)
		planta.indice_etapa = indice
		var duracion: int = LULO.etapas[indice].duracion_dias
		_cuidar(planta, duracion - 1)
		assert_eq(planta.indice_etapa, indice, "etapa %d antes de tiempo" % indice)
		assert_eq(planta.dias_en_etapa, duracion - 1)


func test_transicion_entre_cada_par_de_etapas_consecutivas() -> void:
	for indice in LULO.etapas.size() - 1:
		var planta := Planta.new(LULO)
		planta.indice_etapa = indice
		_cuidar(planta, LULO.etapas[indice].duracion_dias)
		var mensaje: String = "%s -> %s" % [LULO.etapas[indice].id, LULO.etapas[indice + 1].id]
		assert_eq(planta.indice_etapa, indice + 1, mensaje)
		assert_eq(planta.dias_en_etapa, 0, mensaje)
		assert_eq(planta.etapa(), LULO.etapas[indice + 1], mensaje)


func test_el_consumo_devuelto_sale_de_los_datos_de_la_etapa() -> void:
	for indice in LULO.etapas.size():
		var planta := Planta.new(LULO)
		planta.indice_etapa = indice
		var consumo: ConsumoDiario = planta.avanzar_dia(LLENO, LLENO)
		assert_eq(consumo.agua, LULO.etapas[indice].consumo_agua_diario, "agua %d" % indice)
		var nutrientes: float = LULO.etapas[indice].consumo_nutrientes_diario
		assert_eq(consumo.nutrientes, nutrientes, "nutrientes %d" % indice)


func test_ciclo_completo_de_semilla_a_maduracion_con_los_dias_de_los_datos() -> void:
	var total: int = ParcelaDePrueba.dias_hasta_madurar()
	for dia in total:
		assert_false(_planta.es_madura(), "no debe madurar antes del día %d" % total)
		_planta.avanzar_dia(LLENO, LLENO)
	assert_true(_planta.es_madura())
	assert_eq(_planta.indice_etapa, LULO.etapas.size() - 1)
	assert_eq(_planta.edad_dias, total)
	assert_true(_planta.puede_cosechar())


func test_la_maduracion_es_la_etapa_final_y_no_se_pasa_de_ahi() -> void:
	_planta.indice_etapa = LULO.etapas.size() - 1
	_cuidar(_planta, ParcelaDePrueba.dias_hasta_madurar() + 1)
	assert_eq(_planta.indice_etapa, LULO.etapas.size() - 1)
	assert_true(_planta.puede_cosechar())


func test_tras_cosechar_vuelve_a_la_etapa_indicada_por_los_datos() -> void:
	_planta.indice_etapa = LULO.etapas.size() - 1
	_planta.dias_en_etapa = 1
	_planta.reiniciar_tras_cosecha()
	assert_eq(_planta.indice_etapa, LULO.indice_etapa_tras_cosecha)
	assert_eq(_planta.dias_en_etapa, 0)
	assert_false(_planta.puede_cosechar())


func test_tras_la_cosecha_vuelve_a_madurar_con_los_dias_de_los_datos() -> void:
	_planta.indice_etapa = LULO.indice_etapa_tras_cosecha
	var total: int = ParcelaDePrueba.dias_hasta_madurar(LULO, LULO.indice_etapa_tras_cosecha)
	_cuidar(_planta, total - 1)
	assert_false(_planta.es_madura())
	_cuidar(_planta, 1)
	assert_true(_planta.es_madura())


func test_dos_plantas_son_independientes() -> void:
	var otra := Planta.new(LULO)
	_cuidar(_planta, 3)
	assert_eq(otra.edad_dias, 0)
	assert_eq(_progreso(otra), 0)
	assert_eq(otra.salud, _reglas.salud_maxima)
	_descuidar_hasta(otra, Planta.Estado.MUERTA)
	assert_eq(_planta.estado, Planta.Estado.SANA)
	assert_eq(_planta.salud, _reglas.salud_maxima)
	assert_eq(_planta.edad_dias, 3)


func test_la_textura_depende_de_la_etapa_y_del_estado() -> void:
	assert_eq(_planta.textura(), LULO.etapas[0].textura)
	_planta.indice_etapa = 2
	assert_eq(_planta.textura(), LULO.etapas[2].textura)
	_descuidar_hasta(_planta, Planta.Estado.MARCHITA)
	assert_eq(_planta.textura(), LULO.textura_marchita)
	_descuidar_hasta(_planta, Planta.Estado.MUERTA)
	assert_eq(_planta.textura(), LULO.textura_muerta)
