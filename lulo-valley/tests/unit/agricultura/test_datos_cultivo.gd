extends GutTest

const RUTA_LULO: String = "res://datos/cultivos/lulo.tres"
const IDS_ETAPAS: Array[StringName] = [
	&"semilla",
	&"germinacion",
	&"plantula",
	&"crecimiento_vegetativo",
	&"floracion",
	&"fructificacion",
	&"maduracion",
]

var _lulo: DatosCultivo


func before_each() -> void:
	_lulo = load(RUTA_LULO) as DatosCultivo


func test_lulo_se_carga_como_datos_de_cultivo() -> void:
	assert_not_null(_lulo, "lulo.tres debe ser un DatosCultivo")


func test_lulo_tiene_identidad() -> void:
	assert_eq(_lulo.id, "lulo")
	assert_ne(_lulo.nombre, "")


func test_lulo_tiene_las_siete_etapas_en_orden() -> void:
	assert_eq(_lulo.etapas.size(), 7)
	for indice in IDS_ETAPAS.size():
		assert_eq(_lulo.etapas[indice].id, IDS_ETAPAS[indice])
		assert_ne(_lulo.etapas[indice].nombre, "")


func test_todas_las_etapas_duran_al_menos_un_dia() -> void:
	for etapa in _lulo.etapas:
		assert_gt(etapa.duracion_dias, 0, str(etapa.id))


func test_cada_etapa_tiene_su_textura_y_valores_en_rango() -> void:
	var texturas: Array[Texture2D] = []
	for etapa in _lulo.etapas:
		assert_not_null(etapa.textura, str(etapa.id))
		assert_false(texturas.has(etapa.textura), "textura repetida en %s" % etapa.id)
		texturas.append(etapa.textura)
		assert_between(etapa.agua_minima_para_crecer, 0.0, 1.0, str(etapa.id))
		assert_between(etapa.consumo_agua_diario, 0.0, 1.0, str(etapa.id))
		assert_between(etapa.consumo_nutrientes_diario, 0.0, 1.0, str(etapa.id))


func test_el_indice_tras_la_cosecha_es_valido_y_apunta_a_fructificacion() -> void:
	assert_between(_lulo.indice_etapa_tras_cosecha, 0, _lulo.etapas.size() - 2)
	assert_eq(_lulo.etapas[_lulo.indice_etapa_tras_cosecha].id, &"fructificacion")


func test_lulo_apunta_a_sus_items_de_cosecha_y_semilla() -> void:
	assert_eq(_lulo.item_cosecha.id, "lulo")
	assert_eq(_lulo.item_semilla.id, "semilla_lulo")
	assert_gt(_lulo.rendimiento, 0)


func test_las_reglas_de_salud_son_coherentes() -> void:
	var reglas: ReglasSalud = _lulo.reglas_salud
	assert_not_null(reglas)
	assert_gt(reglas.salud_maxima, 0.0)
	assert_gt(reglas.umbral_marchita, 0.0)
	assert_lt(reglas.umbral_marchita, reglas.salud_maxima)
	assert_between(reglas.umbral_nutrientes_bajos, 0.0, 1.0)
	assert_gt(reglas.dano_por_dia_sin_agua, 0.0)
	assert_gt(reglas.dano_por_dia_sin_nutrientes, 0.0)
	assert_gt(reglas.recuperacion_diaria_bien_cuidada, 0.0)


func test_lulo_tiene_texturas_para_marchito_y_muerto() -> void:
	assert_not_null(_lulo.textura_marchita)
	assert_not_null(_lulo.textura_muerta)


func test_lulo_es_valido() -> void:
	assert_true(_lulo.es_valido())


func test_un_cultivo_sin_etapas_o_sin_reglas_no_es_valido() -> void:
	assert_false(DatosCultivo.new().es_valido())
	var sin_reglas := _lulo.duplicate() as DatosCultivo
	sin_reglas.reglas_salud = null
	assert_false(sin_reglas.es_valido())


func test_el_indice_tras_la_cosecha_fuera_de_rango_no_es_valido() -> void:
	for indice: int in [-1, _lulo.etapas.size() - 1, _lulo.etapas.size(), 99]:
		var cultivo := _lulo.duplicate() as DatosCultivo
		cultivo.indice_etapa_tras_cosecha = indice
		assert_false(cultivo.es_valido(), "índice %d" % indice)


func test_una_etapa_nula_o_de_duracion_cero_no_es_valida() -> void:
	var cultivo := _lulo.duplicate() as DatosCultivo
	var con_nula: Array[DatosEtapaCultivo] = [null, _lulo.etapas[1]]
	cultivo.etapas = con_nula
	cultivo.indice_etapa_tras_cosecha = 0
	assert_false(cultivo.es_valido(), "etapa nula")
	var corta := DatosEtapaCultivo.new()
	corta.duracion_dias = 0
	var con_cero: Array[DatosEtapaCultivo] = [corta, _lulo.etapas[1]]
	cultivo.etapas = con_cero
	assert_false(cultivo.es_valido(), "duración cero")


func test_los_valores_provisionales_estan_marcados_en_el_archivo() -> void:
	var texto: String = FileAccess.get_file_as_string(RUTA_LULO)
	assert_string_contains(texto, "PROVISIONAL")


func test_una_salud_maxima_no_positiva_no_es_valida() -> void:
	var cultivo := _lulo.duplicate() as DatosCultivo
	cultivo.reglas_salud = _lulo.reglas_salud.duplicate() as ReglasSalud
	cultivo.reglas_salud.salud_maxima = 0.0
	cultivo.reglas_salud.umbral_marchita = -1.0
	assert_false(cultivo.es_valido())


func test_un_umbral_marchita_no_menor_que_la_salud_maxima_no_es_valido() -> void:
	var cultivo := _lulo.duplicate() as DatosCultivo
	cultivo.reglas_salud = _lulo.reglas_salud.duplicate() as ReglasSalud
	cultivo.reglas_salud.umbral_marchita = cultivo.reglas_salud.salud_maxima
	assert_false(cultivo.es_valido())


func test_un_cultivo_sin_item_de_cosecha_no_es_valido() -> void:
	var cultivo := _lulo.duplicate() as DatosCultivo
	cultivo.item_cosecha = null
	assert_false(cultivo.es_valido())
