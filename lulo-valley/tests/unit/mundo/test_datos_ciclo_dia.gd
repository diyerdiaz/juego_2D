extends GutTest

const DATOS_REALES: DatosCicloDia = preload("res://datos/mundo/ciclo_dia.tres")
const NEGRO: Color = Color(0, 0, 0, 1)
const BLANCO: Color = Color(1, 1, 1, 1)
const GRIS: Color = Color(0.5, 0.5, 0.5, 1)

var _datos: DatosCicloDia


func before_each() -> void:
	_datos = DatosCicloDia.new()
	_datos.minutos = PackedInt32Array([6 * 60, 12 * 60, 18 * 60])
	_datos.colores = PackedColorArray([GRIS, BLANCO, NEGRO])


func test_en_una_hora_clave_da_exactamente_su_color() -> void:
	assert_eq(_datos.color_en(6 * 60), GRIS)
	assert_eq(_datos.color_en(12 * 60), BLANCO)
	assert_eq(_datos.color_en(18 * 60), NEGRO)


func test_entre_dos_horas_clave_interpola() -> void:
	assert_eq(_datos.color_en(9 * 60), GRIS.lerp(BLANCO, 0.5))
	assert_eq(_datos.color_en(15 * 60), BLANCO.lerp(NEGRO, 0.5))


func test_de_la_ultima_clave_a_la_primera_da_la_vuelta_por_la_medianoche() -> void:
	var tramo: float = float(24 * 60 - 18 * 60 + 6 * 60)
	var esperado: Color = NEGRO.lerp(GRIS, 6.0 * 60.0 / tramo)
	assert_eq(_datos.color_en(24 * 60), esperado)


func test_los_minutos_pasada_la_medianoche_equivalen_a_la_madrugada() -> void:
	assert_eq(_datos.color_en(25 * 60), _datos.color_en(60))


func test_los_datos_validos_exigen_claves_ordenadas_y_un_color_por_hora() -> void:
	assert_true(_datos.es_valido())
	_datos.colores = PackedColorArray([GRIS])
	assert_false(_datos.es_valido(), "distinta cantidad de horas y colores")
	_datos.colores = PackedColorArray([GRIS, BLANCO, NEGRO])
	_datos.minutos = PackedInt32Array([12 * 60, 6 * 60, 18 * 60])
	assert_false(_datos.es_valido(), "horas desordenadas")


func test_sin_claves_no_es_valido() -> void:
	assert_false(DatosCicloDia.new().es_valido())


func test_los_datos_reales_son_validos() -> void:
	assert_true(DATOS_REALES.es_valido())


func test_los_datos_reales_son_claros_de_dia_y_oscuros_de_noche() -> void:
	var mediodia: Color = DATOS_REALES.color_en(12 * 60)
	var noche: Color = DATOS_REALES.color_en(22 * 60)
	assert_gt(mediodia.get_luminance(), 0.95)
	assert_lt(noche.get_luminance(), 0.45)
	assert_eq(DATOS_REALES.color_en(24 * 60 + 60), noche, "la madrugada sigue siendo noche")


func test_los_datos_reales_tienen_atardecer_calido_hacia_las_18() -> void:
	var atardecer: Color = DATOS_REALES.color_en(18 * 60)
	assert_gt(atardecer.r, atardecer.b, "el atardecer es más rojizo que azul")
	assert_lt(atardecer.get_luminance(), DATOS_REALES.color_en(12 * 60).get_luminance())


func test_los_datos_reales_amanecen_hacia_las_6() -> void:
	var madrugada: Color = DATOS_REALES.color_en(5 * 60)
	var amanecer: Color = DATOS_REALES.color_en(6 * 60)
	assert_gt(amanecer.get_luminance(), madrugada.get_luminance())


func test_la_luz_de_interior_es_clara() -> void:
	assert_gt(DATOS_REALES.color_interior.get_luminance(), 0.8)
