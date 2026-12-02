extends GutTest
## La alborada es un reto sin prisa: no la cierra el reloj ni se manda a dormir a las 2:00.

const FICHA: DatosEventoFestivo = preload("res://datos/eventos/alborada_diciembre.tres")


func test_la_ficha_no_tiene_duracion_y_extiende_la_noche() -> void:
	assert_eq(FICHA.duracion_minutos, 0)
	assert_true(FICHA.extiende_la_noche())
	assert_gt(FICHA.extiende_noche_hasta, Calendario.MINUTOS_HORA_LIMITE)
	assert_true(FICHA.es_valido())


func test_sigue_siendo_el_1_de_diciembre_a_las_20() -> void:
	assert_eq([FICHA.mes, FICHA.dia, FICHA.hora_inicio_juego], [12, 1, 20 * 60])
