extends GutTest
## La novena residente se puede callar mientras otro evento (José y María) usa a sus elfos, y
## volver a su guion después. La pausa solo la pide un evento, nunca la fecha.

const ESCENA: PackedScene = preload("res://scenes/mundo/novena.tscn")
const FECHA_NOVENA: Dictionary = {"year": 2026, "month": 12, "day": 16}


func _crear() -> Novena:
	var novena := ESCENA.instantiate() as Novena
	novena.fecha = FECHA_NOVENA
	novena.guion = GuionDePrueba.corto()
	add_child_autofree(novena)
	return novena


func test_el_16_de_diciembre_la_novena_corre_por_si_sola() -> void:
	var novena := _crear()
	assert_true(novena.corriendo())
	assert_false(novena.en_espera())


func test_pausar_detiene_el_guion_y_no_avanza() -> void:
	var novena := _crear()
	novena.pausar_guion()
	var indice: int = novena.indice_actual()
	novena.avanzar(100.0)
	assert_false(novena.corriendo())
	assert_true(novena.en_espera())
	assert_eq(novena.indice_actual(), indice)


func test_pausar_cierra_los_globos_de_los_elfos() -> void:
	var novena := _crear()
	assert_not_null(novena.portavoz().globo_actual())
	novena.pausar_guion()
	for elfo: Elfo in novena.elfos:
		assert_null(elfo.globo_actual())


func test_reanudar_vuelve_a_correr_el_guion() -> void:
	var novena := _crear()
	novena.pausar_guion()
	novena.reanudar_guion()
	assert_true(novena.corriendo())
	assert_false(novena.en_espera())
	assert_not_null(novena.portavoz().globo_actual())


func test_reanudar_sin_haber_pausado_no_reinicia_nada() -> void:
	var novena := _crear()
	novena.avanzar(2.0)
	var indice: int = novena.indice_actual()
	novena.reanudar_guion()
	assert_eq(novena.indice_actual(), indice)


func test_una_novena_apagada_no_se_enciende_con_reanudar() -> void:
	var novena := ESCENA.instantiate() as Novena
	novena.fecha = {"year": 2026, "month": 7, "day": 4}
	add_child_autofree(novena)
	novena.pausar_guion()
	novena.reanudar_guion()
	assert_false(novena.corriendo())
	assert_false(novena.esta_activa())


func test_pausada_ignora_la_bienvenida() -> void:
	var novena := _crear()
	novena.pausar_guion()
	novena.saludar()
	assert_null(novena.portavoz().globo_actual())


func test_si_la_novena_se_apaga_en_espera_reanudar_limpia_la_espera() -> void:
	var novena := _crear()
	novena.pausar_guion()
	TemporadaNavidad.fecha_forzada = {"year": 2026, "month": 12, "day": 1}
	novena.reevaluar()
	novena.reanudar_guion()
	assert_false(novena.en_espera())
	assert_false(novena.corriendo())
	TemporadaNavidad.fecha_forzada = {}
