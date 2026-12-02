extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/novena.tscn")
const FECHA_NOVENA: Dictionary = {"year": 2026, "month": 12, "day": 20}
const FECHA_VERANO: Dictionary = {"year": 2026, "month": 7, "day": 4}


func _crear(fecha: Dictionary) -> Novena:
	var novena := ESCENA.instantiate() as Novena
	novena.fecha = fecha
	novena.ejecutar_al_iniciar = false
	return novena


func test_en_verano_la_novena_no_aparece() -> void:
	var novena := _crear(FECHA_VERANO)
	add_child_autofree(novena)
	assert_false(novena.esta_activa())
	assert_false(novena.visible)
	assert_eq(novena.elfos.size(), 0)
	assert_false((novena.get_node("ZonaNovena") as Area2D).is_in_group("interactuables"))
	assert_false(novena.corriendo())


func test_el_modo_forzado_la_activa_fuera_de_temporada() -> void:
	var novena := _crear(FECHA_VERANO)
	novena.forzar_activa = true
	add_child_autofree(novena)
	assert_true(novena.esta_activa())
	assert_eq(novena.elfos.size(), 6)


func test_sin_activacion_por_fecha_esta_siempre_activa() -> void:
	var novena := _crear(FECHA_VERANO)
	novena.activa_por_fecha = false
	add_child_autofree(novena)
	assert_true(novena.esta_activa())


func test_la_funcion_pura_de_temporada_esta_en_la_novena() -> void:
	assert_true(Novena.es_temporada_novena(FECHA_NOVENA))
	assert_false(Novena.es_temporada_novena(FECHA_VERANO))
