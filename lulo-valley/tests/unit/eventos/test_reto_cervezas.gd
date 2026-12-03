extends GutTest
## Estado de las cervezas de la alborada: en la mesa, en la mano, robada, recuperada, entregada.

const TOTAL: int = 4

var _reto: RetoCervezas


func before_each() -> void:
	_reto = RetoCervezas.new(TOTAL)


func _recoger(cantidad: int) -> void:
	for _vuelta in cantidad:
		_reto.recoger()


func test_al_empezar_todas_estan_en_la_mesa() -> void:
	assert_eq(_reto.total(), TOTAL)
	assert_eq(_reto.en_mesa(), TOTAL)
	assert_eq(_reto.en_mano(), 0)
	assert_eq(_reto.robadas(), 0)
	assert_eq(_reto.entregadas(), 0)
	for indice in TOTAL:
		assert_eq(_reto.estado(indice), RetoCervezas.EstadoCerveza.EN_MESA)
	assert_false(_reto.esta_completado())


func test_una_cantidad_negativa_se_toma_como_cero_y_nunca_se_completa() -> void:
	var vacio := RetoCervezas.new(-3)
	assert_eq(vacio.total(), 0)
	assert_false(vacio.esta_completado())
	assert_eq(vacio.recoger(), RetoCervezas.SIN_CERVEZA)


func test_recoger_toma_la_siguiente_cerveza_de_la_mesa() -> void:
	assert_eq(_reto.recoger(), 0)
	assert_eq(_reto.recoger(), 1)
	assert_eq(_reto.estado(0), RetoCervezas.EstadoCerveza.EN_MANO)
	assert_eq(_reto.en_mesa(), 2)
	assert_eq(_reto.en_mano(), 2)


func test_recoger_sin_cervezas_en_la_mesa_devuelve_sin_cerveza() -> void:
	_recoger(TOTAL)
	assert_eq(_reto.recoger(), RetoCervezas.SIN_CERVEZA)
	assert_eq(_reto.en_mano(), TOTAL)


func test_robar_en_mano_se_lleva_solo_las_que_se_llevan_y_las_marca_robadas() -> void:
	_recoger(2)
	assert_eq(_reto.robar_en_mano(), [0, 1])
	assert_eq(_reto.estado(0), RetoCervezas.EstadoCerveza.ROBADA)
	assert_eq(_reto.estado(2), RetoCervezas.EstadoCerveza.EN_MESA)
	assert_eq(_reto.robadas(), 2)
	assert_eq(_reto.en_mano(), 0)


func test_robar_sin_nada_en_la_mano_no_roba_nada() -> void:
	assert_eq(_reto.robar_en_mano(), [])
	assert_eq(_reto.robadas(), 0)


func test_recuperar_una_robada_vuelve_a_la_mano() -> void:
	_recoger(2)
	_reto.robar_en_mano()
	assert_true(_reto.recuperar(1))
	assert_eq(_reto.estado(1), RetoCervezas.EstadoCerveza.RECUPERADA)
	assert_eq(_reto.robadas(), 1)
	assert_eq(_reto.en_mano(), 1, "la recuperada cuenta como llevada")


func test_solo_se_recupera_una_cerveza_robada() -> void:
	_recoger(1)
	assert_false(_reto.recuperar(0), "en la mano no está robada")
	assert_false(_reto.recuperar(3), "en la mesa no está robada")
	_reto.robar_en_mano()
	assert_true(_reto.recuperar(0))
	assert_false(_reto.recuperar(0), "ya recuperada")


func test_indices_fuera_de_rango_se_ignoran() -> void:
	assert_false(_reto.recuperar(-1))
	assert_false(_reto.recuperar(TOTAL))
	assert_eq(_reto.estado(-1), RetoCervezas.EstadoCerveza.INEXISTENTE)
	assert_eq(_reto.estado(TOTAL), RetoCervezas.EstadoCerveza.INEXISTENTE)
	assert_eq(_reto.en_mesa(), TOTAL, "un índice inválido no altera nada")


func test_las_recuperadas_no_se_vuelven_a_robar() -> void:
	_recoger(2)
	_reto.robar_en_mano()
	_reto.recuperar(0)
	_recoger(1)
	assert_eq(_reto.robar_en_mano(), [2], "solo la que llegó directo de la mesa")
	assert_eq(_reto.estado(0), RetoCervezas.EstadoCerveza.RECUPERADA)


func test_entregar_da_las_que_lleva_incluidas_las_recuperadas() -> void:
	_recoger(2)
	_reto.robar_en_mano()
	_reto.recuperar(1)
	_recoger(1)
	assert_eq(_reto.entregar(), [1, 2])
	assert_eq(_reto.entregadas(), 2)
	assert_eq(_reto.en_mano(), 0)
	assert_eq(_reto.estado(0), RetoCervezas.EstadoCerveza.ROBADA, "la robada sigue robada")


func test_entregar_con_las_manos_vacias_no_entrega_nada() -> void:
	assert_eq(_reto.entregar(), [])
	assert_eq(_reto.entregadas(), 0)


func test_una_entregada_no_se_vuelve_a_entregar_ni_a_robar() -> void:
	_recoger(1)
	_reto.entregar()
	assert_eq(_reto.entregar(), [])
	assert_eq(_reto.robar_en_mano(), [])
	assert_false(_reto.recuperar(0))


func test_se_completa_al_entregar_las_cuatro() -> void:
	_recoger(2)
	_reto.entregar()
	assert_false(_reto.esta_completado())
	_recoger(2)
	_reto.entregar()
	assert_true(_reto.esta_completado())
	assert_eq(_reto.entregadas(), TOTAL)


func test_un_reto_con_robos_se_completa_tras_recuperarlo_todo() -> void:
	_recoger(TOTAL)
	for indice in _reto.robar_en_mano():
		_reto.recuperar(indice)
	_reto.entregar()
	assert_true(_reto.esta_completado())


func test_faltan_por_recoger_cuenta_las_de_la_mesa() -> void:
	_recoger(3)
	assert_eq(_reto.en_mesa(), 1)
	assert_eq(_reto.faltan_por_entregar(), TOTAL)


func test_texto_contador_muestra_las_entregadas_sobre_el_total() -> void:
	assert_eq(_reto.texto_contador(), "0 / 4")
	_recoger(2)
	_reto.entregar()
	assert_eq(_reto.texto_contador(), "2 / 4")
