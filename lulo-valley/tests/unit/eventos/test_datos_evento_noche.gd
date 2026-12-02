extends GutTest

const ESCENA_VACIA: PackedScene = preload("res://scenes/mundo/ciclo_dia.tscn")

var _datos: DatosEventoFestivo


func before_each() -> void:
	_datos = DatosEventoFestivo.new()
	_datos.id = &"prueba"
	_datos.nombre = "Evento de prueba"
	_datos.mes = 12
	_datos.dia = 24
	_datos.hora_inicio_juego = 24 * 60
	_datos.escena = ESCENA_VACIA


func test_por_defecto_el_evento_no_extiende_la_noche() -> void:
	assert_eq(_datos.extiende_noche_hasta, 0)
	assert_false(_datos.extiende_la_noche())
	assert_true(_datos.es_valido())


func test_un_evento_con_noche_extendida_es_valido() -> void:
	_datos.extiende_noche_hasta = 31 * 60
	assert_true(_datos.extiende_la_noche())
	assert_true(_datos.es_valido())


func test_extender_la_noche_a_una_hora_anterior_al_limite_es_invalido() -> void:
	_datos.extiende_noche_hasta = Calendario.MINUTOS_HORA_LIMITE
	assert_false(_datos.es_valido())
