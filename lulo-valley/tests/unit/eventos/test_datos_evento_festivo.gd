extends GutTest

const ESCENA_VACIA: PackedScene = preload("res://scenes/mundo/ciclo_dia.tscn")

var _datos: DatosEventoFestivo


func before_each() -> void:
	_datos = DatosEventoFestivo.new()
	_datos.id = &"prueba"
	_datos.nombre = "Evento de prueba"
	_datos.mes = 12
	_datos.dia = 1
	_datos.hora_inicio_juego = 20 * 60
	_datos.escena = ESCENA_VACIA


func _fecha(anio: int, mes: int, dia: int) -> Dictionary:
	return {"year": anio, "month": mes, "day": dia}


func _numero(fecha: Dictionary, clave: String) -> int:
	return fecha[clave] as int


func test_un_evento_de_un_dia_solo_ocurre_ese_dia() -> void:
	assert_true(_datos.ocurre_en(_fecha(2026, 12, 1)))
	assert_false(_datos.ocurre_en(_fecha(2026, 12, 2)))
	assert_false(_datos.ocurre_en(_fecha(2026, 11, 1)))


func test_un_evento_con_dia_fin_ocurre_en_todo_el_rango() -> void:
	_datos.dia = 16
	_datos.dia_fin = 24
	assert_true(_datos.ocurre_en(_fecha(2026, 12, 16)))
	assert_true(_datos.ocurre_en(_fecha(2026, 12, 20)))
	assert_true(_datos.ocurre_en(_fecha(2026, 12, 24)))
	assert_false(_datos.ocurre_en(_fecha(2026, 12, 15)))
	assert_false(_datos.ocurre_en(_fecha(2026, 12, 25)))


func test_una_fecha_incompleta_no_coincide() -> void:
	assert_false(_datos.ocurre_en({}))
	assert_false(_datos.ocurre_en({"month": 12}))


func test_la_proxima_fecha_es_hoy_si_hoy_es_el_dia() -> void:
	assert_eq(_datos.proxima_fecha(_fecha(2026, 12, 1)), _fecha(2026, 12, 1))


func test_la_proxima_fecha_cae_este_anio_si_aun_no_llega() -> void:
	_datos.mes = 12
	_datos.dia = 16
	_datos.dia_fin = 24
	var proxima: Dictionary = _datos.proxima_fecha(_fecha(2026, 12, 1))
	assert_eq(_numero(proxima, "year"), 2026)
	assert_eq(_numero(proxima, "day"), 16)


func test_la_proxima_fecha_pasa_al_anio_siguiente_si_ya_paso() -> void:
	_datos.mes = 1
	_datos.dia = 1
	var proxima: Dictionary = _datos.proxima_fecha(_fecha(2026, 12, 1))
	assert_eq(_numero(proxima, "year"), 2027)
	assert_eq(_numero(proxima, "month"), 1)
	assert_eq(_numero(proxima, "day"), 1)
	assert_eq(_numero(_datos.proxima_fecha(_fecha(2027, 1, 2)), "year"), 2028)


func test_un_evento_correcto_es_valido() -> void:
	assert_true(_datos.es_valido())


func test_sin_id_o_sin_nombre_no_es_valido() -> void:
	_datos.id = &""
	assert_false(_datos.es_valido())
	_datos.id = &"prueba"
	_datos.nombre = ""
	assert_false(_datos.es_valido())


func test_el_mes_y_el_dia_deben_existir() -> void:
	_datos.mes = 13
	assert_false(_datos.es_valido())
	_datos.mes = 2
	_datos.dia = 30
	assert_false(_datos.es_valido(), "30 de febrero no existe")


func test_dia_fin_no_puede_ser_anterior_al_dia() -> void:
	_datos.dia = 16
	_datos.dia_fin = 10
	assert_false(_datos.es_valido())


func test_la_hora_debe_caber_en_el_dia_de_juego() -> void:
	_datos.hora_inicio_juego = Calendario.MINUTOS_INICIO_DIA - 1
	assert_false(_datos.es_valido(), "antes de que amanezca el día de juego")
	_datos.hora_inicio_juego = Calendario.MINUTOS_HORA_LIMITE
	assert_false(_datos.es_valido(), "a la hora de dormir ya no se puede empezar")
	_datos.hora_inicio_juego = 24 * 60
	assert_true(_datos.es_valido(), "las 00:00 del día de juego son el minuto 1440")


func test_la_duracion_no_puede_ser_negativa() -> void:
	_datos.duracion_minutos = -1
	assert_false(_datos.es_valido())


func test_sin_escena_no_es_valido_salvo_que_resida_en_la_granja() -> void:
	_datos.escena = null
	assert_false(_datos.es_valido())
	_datos.nodo_residente = &"Novena"
	assert_true(_datos.es_valido())
	assert_true(_datos.es_residente())
