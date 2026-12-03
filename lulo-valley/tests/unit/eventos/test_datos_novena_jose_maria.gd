extends GutTest
## Textos del evento de José y María: avisos, gritos de susto, alivio y versos de la novena.

const RUTA_FICHA: String = "res://datos/eventos/celebraciones/novena_jose_maria.tres"

var _datos: DatosNovenaJoseMaria


func before_each() -> void:
	_datos = DatosNovenaJoseMaria.new()
	_datos.mensaje_inicio = "Vamos"
	_datos.frases_susto = PackedStringArray(["¡Ay!", "¡Auxilio!"])
	_datos.frases_alivio = PackedStringArray(["Gracias", "Seguimos"])
	_datos.versos = PackedStringArray(["a", "b"])
	_datos.mensaje_llegada = "Llegamos"
	_datos.duracion_globo = 3.0
	_datos.pausa_entre_versos = 0.5


func test_con_todos_los_textos_es_valido() -> void:
	assert_true(_datos.es_valido())


func test_sin_versos_no_es_valido() -> void:
	_datos.versos = PackedStringArray()
	assert_false(_datos.es_valido())


func test_sin_frases_de_susto_o_alivio_no_es_valido() -> void:
	_datos.frases_susto = PackedStringArray()
	assert_false(_datos.es_valido())
	_datos.frases_susto = PackedStringArray(["¡Ay!"])
	_datos.frases_alivio = PackedStringArray()
	assert_false(_datos.es_valido())


func test_sin_mensajes_de_inicio_o_llegada_no_es_valido() -> void:
	_datos.mensaje_inicio = ""
	assert_false(_datos.es_valido())
	_datos.mensaje_inicio = "Vamos"
	_datos.mensaje_llegada = ""
	assert_false(_datos.es_valido())


func test_una_duracion_de_globo_no_positiva_no_es_valida() -> void:
	_datos.duracion_globo = 0.0
	assert_false(_datos.es_valido())


func test_la_pausa_negativa_no_es_valida() -> void:
	_datos.pausa_entre_versos = -1.0
	assert_false(_datos.es_valido())


func test_las_frases_de_susto_y_alivio_rotan() -> void:
	assert_eq(_datos.frase_de_susto(0), "¡Ay!")
	assert_eq(_datos.frase_de_susto(3), "¡Auxilio!")
	assert_eq(_datos.frase_de_alivio(0), "Gracias")
	assert_eq(_datos.frase_de_alivio(2), "Gracias")


func test_la_ficha_real_es_valida() -> void:
	var ficha := load(RUTA_FICHA) as DatosNovenaJoseMaria
	assert_not_null(ficha)
	assert_true(ficha.es_valido())
	assert_gte(ficha.versos.size(), 6)
