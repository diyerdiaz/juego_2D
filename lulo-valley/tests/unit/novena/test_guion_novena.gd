extends GutTest

const RUTA_GUION: String = "res://datos/novena/guion_novena.tres"
const CANTIDAD_ELFOS: int = 6

var _guion: GuionNovena


func before_each() -> void:
	_guion = load(RUTA_GUION) as GuionNovena


func test_el_guion_se_carga_como_recurso() -> void:
	assert_not_null(_guion)
	assert_gt(_guion.pasos.size(), 0)


func test_el_guion_es_valido_para_seis_elfos() -> void:
	assert_true(_guion.es_valido(CANTIDAD_ELFOS))


func test_todos_los_pasos_duran_mas_de_cero() -> void:
	for paso: PasoNovena in _guion.pasos:
		assert_gt(paso.duracion, 0.0, "paso '%s'" % paso.frase)


func test_todos_los_pasos_usan_elfos_y_acciones_que_existen() -> void:
	for paso: PasoNovena in _guion.pasos:
		assert_between(paso.elfo, PasoNovena.TODOS, CANTIDAD_ELFOS - 1)
		assert_true(PasoNovena.ACCIONES.has(paso.accion), "accion '%s'" % paso.accion)


func test_el_guion_tiene_todas_las_etapas_de_la_novena() -> void:
	var etapas: Array[StringName] = []
	for paso: PasoNovena in _guion.pasos:
		etapas.append(paso.etapa)
	for etapa: StringName in PasoNovena.ETAPAS:
		assert_true(etapas.has(etapa), "falta la etapa %s" % etapa)


func test_las_etapas_van_en_el_orden_de_la_tradicion() -> void:
	var orden: Array[StringName] = []
	for paso: PasoNovena in _guion.pasos:
		if orden.is_empty() or orden[-1] != paso.etapa:
			orden.append(paso.etapa)
	assert_eq(orden, PasoNovena.ETAPAS)


func test_la_oracion_reza_y_los_gozos_cantan() -> void:
	for paso: PasoNovena in _guion.pasos:
		if paso.etapa == PasoNovena.ETAPA_ORACION:
			assert_eq(paso.accion, &"rezar")
		elif paso.etapa == PasoNovena.ETAPA_GOZOS:
			assert_eq(paso.accion, &"cantar")


func test_los_villancicos_usan_instrumentos_y_aplausos() -> void:
	var acciones: Array[StringName] = []
	for paso: PasoNovena in _guion.pasos:
		if paso.etapa == PasoNovena.ETAPA_VILLANCICOS:
			acciones.append(paso.accion)
	assert_true(acciones.has(&"tocar_instrumento"))
	assert_true(acciones.has(&"aplaudir"))


func test_las_frases_son_cortas_y_la_pausa_no_habla() -> void:
	for paso: PasoNovena in _guion.pasos:
		assert_lt(paso.frase.length(), 80)
		if paso.etapa == PasoNovena.ETAPA_PAUSA:
			assert_eq(paso.frase, "")
			assert_eq(paso.accion, &"quieto")


func test_la_bienvenida_esta_en_los_datos() -> void:
	assert_ne(_guion.bienvenida, "")
	assert_gt(_guion.duracion_bienvenida, 0.0)


func test_un_guion_con_elfo_inexistente_es_invalido() -> void:
	var paso := PasoNovena.new()
	paso.elfo = 9
	paso.accion = &"rezar"
	paso.duracion = 1.0
	var guion := GuionNovena.new()
	guion.pasos = [paso]
	assert_false(guion.es_valido(CANTIDAD_ELFOS))


func test_un_paso_sin_duracion_o_con_accion_desconocida_es_invalido() -> void:
	var paso := PasoNovena.new()
	paso.accion = &"rezar"
	paso.duracion = 0.0
	assert_false(paso.es_valido(CANTIDAD_ELFOS))
	paso.duracion = 1.0
	paso.accion = &"bailar"
	assert_false(paso.es_valido(CANTIDAD_ELFOS))


func test_un_guion_vacio_es_invalido() -> void:
	assert_false(GuionNovena.new().es_valido(CANTIDAD_ELFOS))


func test_el_siguiente_villancico_se_busca_desde_la_pausa() -> void:
	var pausa: int = _guion.pasos.size() - 1
	var siguiente: int = _guion.indice_siguiente_villancico(pausa)
	assert_eq(_guion.pasos[siguiente].etapa, PasoNovena.ETAPA_VILLANCICOS)
	assert_lt(siguiente, pausa, "da la vuelta al guion")


func test_el_siguiente_villancico_avanza_dentro_de_los_villancicos() -> void:
	var primero: int = _guion.indice_siguiente_villancico(0)
	var segundo: int = _guion.indice_siguiente_villancico(primero)
	assert_gt(segundo, primero)
