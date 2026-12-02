extends GutTest

const FICHA: String = "res://datos/eventos/celebraciones/nochebuena_textos.tres"

var _datos: DatosNochebuena


func before_each() -> void:
	_datos = (load(FICHA) as DatosNochebuena).duplicate() as DatosNochebuena


func test_los_textos_de_la_noche_son_validos() -> void:
	assert_not_null(_datos)
	assert_true(_datos.es_valido())


func test_hay_un_comentario_distinto_para_cada_regalo() -> void:
	assert_eq(_datos.frases_regalo.size(), _datos.cantidad_regalos)
	var vistos: Dictionary = {}
	for frase: String in _datos.frases_regalo:
		assert_false(frase.is_empty())
		assert_false(vistos.has(frase), "repetida: %s" % frase)
		vistos[frase] = true


func test_hay_una_frase_amable_distinta_para_cada_elfo_sin_regalo() -> void:
	assert_eq(_datos.frases_sin_regalo.size(), _datos.cantidad_regalos)
	assert_eq(_datos.frases_sin_regalo.size(), _datos_unicos(_datos.frases_sin_regalo))


func test_frase_del_elfo_usa_el_comentario_del_regalo_recibido() -> void:
	assert_eq(_datos.frase_del_elfo(0, 2), _datos.frases_regalo[2])


func test_frase_del_elfo_sin_regalo_usa_su_propia_frase_amable() -> void:
	var sin: int = PersecucionRegalos.SIN_REGALO
	assert_eq(_datos.frase_del_elfo(3, sin), _datos.frases_sin_regalo[3])


func test_los_mensajes_de_mision_victoria_y_derrota_existen() -> void:
	assert_false(_datos.mensaje_mision.is_empty())
	assert_false(_datos.mensaje_victoria.is_empty())
	assert_false(_datos.mensaje_derrota.is_empty())
	assert_eq(_datos.saludo_papa_noel, "¡Jo, jo, jo!")


func test_un_dato_con_frases_repetidas_es_invalido() -> void:
	_datos.frases_regalo[1] = _datos.frases_regalo[0]
	assert_false(_datos.es_valido())


func _datos_unicos(frases: PackedStringArray) -> int:
	var vistos: Dictionary = {}
	for frase: String in frases:
		vistos[frase] = true
	return vistos.size()
