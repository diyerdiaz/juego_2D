extends GutTest


func test_los_valores_por_defecto_son_positivos_y_coherentes() -> void:
	var datos := DatosClimaNavidad.new()
	assert_gt(datos.cantidad_bolas, 0)
	assert_gt(datos.cantidad_hilos, 0)
	assert_gt(datos.velocidad_caida, 0.0)
	assert_gt(datos.vida_bolas, 0.0)
	assert_lte(datos.intervalo_rafaga_min, datos.intervalo_rafaga_max)
	assert_lte(datos.fuerza_rafaga_min, datos.fuerza_rafaga_max)
	assert_lte(datos.amortiguacion_min, datos.amortiguacion_max)


func test_la_bola_alcanza_la_parte_baja_de_la_vista_antes_de_morir() -> void:
	var datos := DatosClimaNavidad.new()
	assert_gt(datos.vida_bolas * datos.velocidad_caida, datos.alto_area)


func test_el_archivo_de_datos_por_defecto_carga() -> void:
	var datos := load("res://datos/clima/datos_clima_navidad.tres") as DatosClimaNavidad
	assert_not_null(datos)
