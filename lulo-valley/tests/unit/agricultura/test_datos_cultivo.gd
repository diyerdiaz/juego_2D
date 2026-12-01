extends GutTest

const RUTA_LULO: String = "res://datos/cultivos/lulo.tres"


func test_lulo_se_carga_como_datos_de_cultivo() -> void:
	var cultivo := load(RUTA_LULO) as DatosCultivo
	assert_not_null(cultivo, "lulo.tres debe ser un DatosCultivo")


func test_lulo_tiene_identidad() -> void:
	var cultivo := load(RUTA_LULO) as DatosCultivo
	assert_eq(cultivo.id, "lulo")
	assert_ne(cultivo.nombre, "")


func test_lulo_tiene_cinco_etapas_con_dias_positivos() -> void:
	var cultivo := load(RUTA_LULO) as DatosCultivo
	assert_eq(cultivo.dias_por_etapa.size(), 5)
	for dias in cultivo.dias_por_etapa:
		assert_gt(dias, 0)


func test_lulo_usa_los_valores_provisionales() -> void:
	var cultivo := load(RUTA_LULO) as DatosCultivo
	assert_eq(cultivo.dias_por_etapa, [1, 2, 3, 2, 2] as Array[int])
