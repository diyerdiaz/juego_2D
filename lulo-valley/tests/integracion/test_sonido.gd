extends GutTest


func before_each() -> void:
	Sonido.detener_todo()


func after_each() -> void:
	Sonido.detener_todo()


func test_existen_los_buses_de_audio() -> void:
	for nombre: String in ["Master", "Musica", "Efectos"]:
		assert_gte(AudioServer.get_bus_index(nombre), 0, nombre)


func test_un_efecto_conocido_se_reproduce() -> void:
	assert_true(Sonido.efecto(&"estallido"))
	assert_eq(Sonido.ultimo_efecto, &"estallido")
	assert_eq(Sonido.voces_activas(), 1)


func test_un_efecto_desconocido_no_suena() -> void:
	assert_false(Sonido.efecto(&"no_existe"))
	assert_eq(Sonido.voces_activas(), 0)


func test_las_voces_simultaneas_tienen_limite() -> void:
	var aceptados: int = 0
	for i in Sonido.MAX_VOCES + 5:
		if Sonido.efecto(&"silbido_cohete"):
			aceptados += 1
	assert_eq(aceptados, Sonido.MAX_VOCES)
	assert_eq(Sonido.voces_activas(), Sonido.MAX_VOCES)


func test_el_tono_varia_dentro_del_rango() -> void:
	var tonos: Dictionary = {}
	for i in Sonido.MAX_VOCES:
		Sonido.efecto(&"silbido_cohete")
	for tono: float in Sonido.tonos_de_las_voces():
		assert_between(tono, 1.0 - Sonido.VARIACION_TONO, 1.0 + Sonido.VARIACION_TONO)
		tonos[tono] = true
	assert_gt(tonos.size(), 1)


func test_la_musica_arranca_y_se_detiene() -> void:
	assert_true(Sonido.musica(&"villancico"))
	assert_eq(Sonido.musica_actual(), &"villancico")
	assert_true(Sonido.sonando_musica())
	Sonido.detener_musica()
	assert_eq(Sonido.musica_actual(), &"")
	assert_false(Sonido.sonando_musica())


func test_pedir_la_misma_musica_no_la_reinicia() -> void:
	Sonido.musica(&"villancico")
	var reinicios: int = Sonido.arranques_de_musica
	Sonido.musica(&"villancico")
	assert_eq(Sonido.arranques_de_musica, reinicios)


func test_una_musica_desconocida_o_vacia_no_suena() -> void:
	assert_false(Sonido.musica(&"no_existe"))
	assert_false(Sonido.musica(&""))
	assert_false(Sonido.sonando_musica())


func test_cada_cosa_va_a_su_bus() -> void:
	Sonido.musica(&"villancico")
	Sonido.efecto(&"estallido")
	assert_eq(Sonido.bus_de_la_musica(), &"Musica")
	assert_eq(Sonido.bus_de_los_efectos(), &"Efectos")
