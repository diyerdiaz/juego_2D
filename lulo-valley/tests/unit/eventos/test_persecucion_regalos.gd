extends GutTest

const TOTAL: int = 4
const AMANECER: int = 30 * 60

var _persecucion: PersecucionRegalos


func before_each() -> void:
	_persecucion = PersecucionRegalos.new(TOTAL)


func _dejar_todos() -> void:
	for indice in TOTAL:
		_persecucion.dejar_regalo(indice)


func _robar_todos() -> void:
	_dejar_todos()
	for indice in TOTAL:
		_persecucion.robar(indice)


func test_empieza_sin_regalos_recuperados_y_en_curso() -> void:
	assert_eq(_persecucion.total(), TOTAL)
	assert_eq(_persecucion.recuperados(), 0)
	assert_eq(_persecucion.resultado(), PersecucionRegalos.Resultado.EN_CURSO)
	assert_eq(_persecucion.texto_contador(), "0/4")


func test_solo_se_roba_un_regalo_que_esta_en_la_casa() -> void:
	assert_false(_persecucion.robar(0), "todavía no se entregó")
	_persecucion.dejar_regalo(0)
	assert_true(_persecucion.robar(0))
	assert_false(_persecucion.robar(0), "ya está robado")


func test_no_se_deja_dos_veces_el_mismo_regalo_ni_uno_inexistente() -> void:
	assert_true(_persecucion.dejar_regalo(1))
	assert_false(_persecucion.dejar_regalo(1))
	assert_false(_persecucion.dejar_regalo(TOTAL))
	assert_false(_persecucion.dejar_regalo(-1))


func test_solo_se_recupera_un_regalo_robado() -> void:
	_persecucion.dejar_regalo(2)
	assert_false(_persecucion.recuperar(2), "está en la casa, no robado")
	_persecucion.robar(2)
	assert_true(_persecucion.recuperar(2))
	assert_false(_persecucion.recuperar(2), "no se cuenta dos veces")
	assert_eq(_persecucion.recuperados(), 1)


func test_el_contador_sube_con_cada_recuperacion() -> void:
	_robar_todos()
	_persecucion.recuperar(3)
	_persecucion.recuperar(0)
	assert_eq(_persecucion.texto_contador(), "2/4")


func test_cuenta_los_robados_que_siguen_con_los_grunones() -> void:
	_robar_todos()
	_persecucion.recuperar(1)
	assert_eq(_persecucion.pendientes(), 3)
	assert_true(_persecucion.hay_persecucion())


func test_no_hay_persecucion_si_nada_fue_robado_o_ya_se_recuperaron_todos() -> void:
	_dejar_todos()
	assert_false(_persecucion.hay_persecucion())
	_robar_todos_dejados()
	for indice in TOTAL:
		_persecucion.recuperar(indice)
	assert_false(_persecucion.hay_persecucion())


func _robar_todos_dejados() -> void:
	for indice in TOTAL:
		_persecucion.robar(indice)


func test_al_recuperar_los_cuatro_es_victoria_aun_antes_del_amanecer() -> void:
	_robar_todos()
	for indice in TOTAL:
		_persecucion.recuperar(indice)
	assert_eq(_persecucion.resultado(), PersecucionRegalos.Resultado.VICTORIA)


func test_pasado_el_amanecer_con_regalos_faltantes_es_derrota() -> void:
	_robar_todos()
	_persecucion.recuperar(0)
	_persecucion.amanecer()
	assert_eq(_persecucion.resultado(), PersecucionRegalos.Resultado.DERROTA)
	assert_eq(_persecucion.recuperados(), 1)


func test_tras_el_amanecer_ya_no_se_recupera_nada() -> void:
	_robar_todos()
	_persecucion.amanecer()
	assert_false(_persecucion.recuperar(0))
	assert_eq(_persecucion.recuperados(), 0)
	assert_eq(_persecucion.pendientes(), 0, "los Gruñones escaparon con ellos")


func test_el_amanecer_con_todo_recuperado_sigue_siendo_victoria() -> void:
	_robar_todos()
	for indice in TOTAL:
		_persecucion.recuperar(indice)
	_persecucion.amanecer()
	assert_eq(_persecucion.resultado(), PersecucionRegalos.Resultado.VICTORIA)


func test_los_regalos_recuperados_se_ordenan_por_recuperacion() -> void:
	_robar_todos()
	_persecucion.recuperar(2)
	_persecucion.recuperar(0)
	_persecucion.recuperar(3)
	assert_eq(_persecucion.regalos_recuperados(), [2, 0, 3])


func test_cada_elfo_recibe_un_regalo_recuperado_y_los_demas_ninguno() -> void:
	_robar_todos()
	_persecucion.recuperar(2)
	_persecucion.recuperar(0)
	assert_eq(_persecucion.regalo_para_elfo(0), 2)
	assert_eq(_persecucion.regalo_para_elfo(1), 0)
	assert_eq(_persecucion.regalo_para_elfo(2), PersecucionRegalos.SIN_REGALO)
	assert_eq(_persecucion.regalo_para_elfo(3), PersecucionRegalos.SIN_REGALO)


func test_es_amanecer_desde_el_minuto_de_las_6_de_la_manana_siguiente() -> void:
	assert_false(PersecucionRegalos.es_amanecer(AMANECER - 1))
	assert_true(PersecucionRegalos.es_amanecer(AMANECER))
	assert_eq(PersecucionRegalos.MINUTO_AMANECER, AMANECER)
