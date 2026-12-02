extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/novena.tscn")
const FECHA_NOVENA: Dictionary = {"year": 2026, "month": 12, "day": 20}
const ESCENA_JUGADOR: PackedScene = preload("res://scenes/entidades/jugador.tscn")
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


func test_un_guion_invalido_desactiva_la_novena_sin_errores() -> void:
	var novena := _crear(FECHA_NOVENA)
	novena.guion = GuionNovena.new()
	novena.ejecutar_al_iniciar = true
	add_child_autofree(novena)
	assert_false(novena.esta_activa())
	assert_false(novena.visible)
	assert_eq(novena.elfos.size(), 0)
	assert_false(novena.corriendo())


func test_sin_guion_la_novena_tambien_queda_desactivada() -> void:
	var novena := _crear(FECHA_NOVENA)
	novena.guion = null
	add_child_autofree(novena)
	assert_false(novena.esta_activa())


func test_un_guion_con_un_elfo_inexistente_desactiva_la_novena() -> void:
	var guion := GuionNovena.new()
	var paso := PasoNovena.new()
	paso.elfo = 99
	paso.duracion = 2.0
	var pasos: Array[PasoNovena] = [paso]
	guion.pasos = pasos
	var novena := _crear(FECHA_NOVENA)
	novena.guion = guion
	add_child_autofree(novena)
	assert_false(novena.esta_activa())


func test_fuera_de_temporada_el_pesebre_deja_de_titilar() -> void:
	var novena := _crear(FECHA_VERANO)
	add_child_autofree(novena)
	assert_false((novena.get_node("Pesebre") as Pesebre).esta_titilando())


func test_en_temporada_el_pesebre_titila() -> void:
	var novena := _crear(FECHA_NOVENA)
	add_child_autofree(novena)
	assert_true((novena.get_node("Pesebre") as Pesebre).esta_titilando())


func test_fuera_de_temporada_un_jugador_real_frente_a_la_novena_no_interactua() -> void:
	var novena := _crear(FECHA_VERANO)
	add_child_autofree(novena)
	var jugador := ESCENA_JUGADOR.instantiate() as Jugador
	jugador.position = novena.to_global(Vector2(0, 74))
	add_child_autofree(jugador)
	jugador.mirar_hacia(Vector2.UP)
	await wait_physics_frames(3)
	assert_false(jugador.interactuar())
