extends GutTest

const RUTA_SUELO: String = "res://datos/agricultura/suelo_base.tres"
const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")
const APORTE_ABONO: float = 0.5


func _regar_y_pasar_dia(parcela: Parcela) -> void:
	parcela.regar()
	parcela.avanzar_dia()


func test_el_suelo_base_es_un_dato_con_fertilidad_en_rango() -> void:
	var suelo := load(RUTA_SUELO) as DatosSuelo
	assert_not_null(suelo)
	assert_between(suelo.nutrientes_iniciales_suelo, 0.0, 1.0)
	assert_gte(suelo.nutrientes_iniciales_suelo, LULO.reglas_salud.umbral_nutrientes_bajos)


func test_al_preparar_la_tierra_los_nutrientes_toman_el_valor_inicial() -> void:
	var suelo := load(RUTA_SUELO) as DatosSuelo
	var parcela := Parcela.new()
	assert_eq(parcela.nutrientes, 0.0, "sin preparar no hay fertilidad")
	parcela.preparar()
	assert_eq(parcela.nutrientes, suelo.nutrientes_iniciales_suelo)


func test_la_parcela_usa_los_datos_de_suelo_que_se_le_den() -> void:
	var suelo := DatosSuelo.new()
	suelo.nutrientes_iniciales_suelo = 0.25
	var parcela := Parcela.new(suelo)
	parcela.preparar()
	assert_eq(parcela.nutrientes, 0.25)


func test_una_planta_bien_regada_y_sin_abono_madura_sana() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	var total: int = ParcelaDePrueba.dias_hasta_madurar()
	for dia in total:
		assert_false(parcela.puede_cosechar(), "no antes del día %d" % total)
		_regar_y_pasar_dia(parcela)
	assert_true(parcela.puede_cosechar())
	assert_ne(parcela.planta.estado, Planta.Estado.MARCHITA)
	assert_gte(parcela.planta.salud, LULO.reglas_salud.umbral_marchita)


func test_con_abono_cuando_bajan_los_nutrientes_se_mantiene_con_salud_maxima() -> void:
	var parcela := ParcelaDePrueba.sembrada()
	var umbral: float = LULO.reglas_salud.umbral_nutrientes_bajos
	for dia in ParcelaDePrueba.dias_hasta_madurar():
		if parcela.nutrientes < umbral + 0.1:
			parcela.abonar(APORTE_ABONO)
		_regar_y_pasar_dia(parcela)
	assert_true(parcela.puede_cosechar())
	assert_eq(parcela.planta.salud, LULO.reglas_salud.salud_maxima)
