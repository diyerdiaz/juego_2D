extends BaseTestPlanta


func test_sin_agua_no_avanza_y_pierde_salud() -> void:
	_planta.avanzar_dia(SIN_AGUA, LLENO)
	assert_eq(_progreso(_planta), 0)
	assert_almost_eq(_planta.salud, _reglas.salud_maxima - _reglas.dano_por_dia_sin_agua, 0.001)


func test_el_agua_minima_de_la_etapa_es_el_limite_para_crecer() -> void:
	var minima: float = _planta.etapa().agua_minima_para_crecer
	var seca := Planta.new(LULO)
	seca.avanzar_dia(minima - 0.01, LLENO)
	assert_eq(_progreso(seca), 0, "justo por debajo no crece")
	var justa := Planta.new(LULO)
	justa.avanzar_dia(minima, LLENO)
	assert_ne(_progreso(justa), 0, "justo en el mínimo crece")


func test_con_nutrientes_bajos_pierde_salud_pero_sigue_creciendo() -> void:
	var bajos: float = _reglas.umbral_nutrientes_bajos - 0.01
	_planta.avanzar_dia(LLENO, bajos)
	var esperada: float = _reglas.salud_maxima - _reglas.dano_por_dia_sin_nutrientes
	assert_almost_eq(_planta.salud, esperada, 0.001)
	assert_ne(_progreso(_planta), 0)


func test_nutrientes_justo_en_el_umbral_no_hacen_dano() -> void:
	_planta.avanzar_dia(LLENO, _reglas.umbral_nutrientes_bajos)
	assert_eq(_planta.salud, _reglas.salud_maxima)


func test_sin_agua_y_sin_nutrientes_los_danos_se_suman() -> void:
	_planta.avanzar_dia(SIN_AGUA, SIN_NUTRIENTES)
	var dano: float = _reglas.dano_por_dia_sin_agua + _reglas.dano_por_dia_sin_nutrientes
	assert_almost_eq(_planta.salud, _reglas.salud_maxima - dano, 0.001)


func test_con_buen_cuidado_recupera_salud() -> void:
	_planta.salud = _reglas.salud_maxima - _reglas.recuperacion_diaria_bien_cuidada * 2.0
	var antes: float = _planta.salud
	_planta.avanzar_dia(LLENO, LLENO)
	assert_almost_eq(_planta.salud, antes + _reglas.recuperacion_diaria_bien_cuidada, 0.001)


func test_la_salud_nunca_supera_el_maximo() -> void:
	_cuidar(_planta, 5)
	assert_eq(_planta.salud, _reglas.salud_maxima)


func test_la_salud_por_debajo_del_umbral_la_marchita() -> void:
	_descuidar_hasta(_planta, Planta.Estado.MARCHITA)
	assert_eq(_planta.estado, Planta.Estado.MARCHITA)
	assert_lt(_planta.salud, _reglas.umbral_marchita)
	assert_gt(_planta.salud, 0.0, "marchita pero no muerta")


func test_marchita_no_crece() -> void:
	_descuidar_hasta(_planta, Planta.Estado.MARCHITA)
	var antes: int = _progreso(_planta)
	_planta.avanzar_dia(LLENO, SIN_NUTRIENTES)
	assert_eq(_planta.estado, Planta.Estado.MARCHITA)
	assert_eq(_progreso(_planta), antes)


func test_marchita_se_recupera_al_volver_a_cuidarla_y_vuelve_a_crecer() -> void:
	_descuidar_hasta(_planta, Planta.Estado.MARCHITA)
	var tope: int = 100
	while _planta.estado == Planta.Estado.MARCHITA and tope > 0:
		_planta.avanzar_dia(LLENO, LLENO)
		tope -= 1
	assert_eq(_planta.estado, Planta.Estado.SANA)
	var antes: int = _progreso(_planta)
	_planta.avanzar_dia(LLENO, LLENO)
	assert_gt(_progreso(_planta), antes)


func test_muere_al_llegar_a_salud_cero() -> void:
	_descuidar_hasta(_planta, Planta.Estado.MUERTA)
	assert_eq(_planta.estado, Planta.Estado.MUERTA)
	assert_eq(_planta.salud, 0.0)
	assert_false(_planta.esta_viva())


func test_una_planta_muerta_no_crece_no_consume_ni_envejece() -> void:
	_descuidar_hasta(_planta, Planta.Estado.MUERTA)
	var edad: int = _planta.edad_dias
	var progreso: int = _progreso(_planta)
	var consumo: ConsumoDiario = _planta.avanzar_dia(LLENO, LLENO)
	assert_eq(_planta.estado, Planta.Estado.MUERTA)
	assert_eq(_planta.salud, 0.0)
	assert_eq(_progreso(_planta), progreso)
	assert_eq(_planta.edad_dias, edad)
	assert_eq(consumo.agua, 0.0)
	assert_eq(consumo.nutrientes, 0.0)


func test_una_planta_muerta_madura_no_se_cosecha() -> void:
	_planta.indice_etapa = LULO.etapas.size() - 1
	_descuidar_hasta(_planta, Planta.Estado.MUERTA)
	assert_false(_planta.puede_cosechar())
