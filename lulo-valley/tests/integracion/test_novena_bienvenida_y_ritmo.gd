extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/novena.tscn")
const FECHA_NOVENA: Dictionary = {"year": 2026, "month": 12, "day": 20}


func _crear(guion: GuionNovena) -> Novena:
	var novena := ESCENA.instantiate() as Novena
	novena.fecha = FECHA_NOVENA
	novena.ejecutar_al_iniciar = false
	novena.guion = guion
	add_child_autofree(novena)
	return novena


func _zona(novena: Novena) -> Area2D:
	return novena.get_node("ZonaNovena") as Area2D


func test_la_bienvenida_la_da_un_elfo_distinto_del_portavoz_del_paso() -> void:
	var novena := _crear(GuionDePrueba.corto())
	novena.iniciar()
	_zona(novena).call("interactuar")
	assert_ne(novena.elfo_de_bienvenida(), novena.portavoz())
	assert_eq(novena.portavoz().globo_actual().texto(), "Uno", "no pisa la frase del paso")
	assert_eq(novena.elfo_de_bienvenida().globo_actual().texto(), "¡Bienvenido!")


func test_la_bienvenida_tambien_esquiva_al_hablante_de_un_paso_individual() -> void:
	var guion := GuionDePrueba.corto()
	guion.elfo_bienvenida = 1
	var novena := _crear(guion)
	novena.iniciar()
	novena.avanzar(2.0)
	novena.avanzar(2.0)
	_zona(novena).call("interactuar")
	assert_eq(novena.elfos[1].globo_actual().texto(), "Tres")
	assert_ne(novena.elfo_de_bienvenida(), novena.elfos[1])
	assert_eq(novena.elfo_de_bienvenida().globo_actual().texto(), "¡Bienvenido!")


func test_el_elfo_de_bienvenida_sigue_el_guion_si_no_choca() -> void:
	var guion := GuionDePrueba.corto()
	guion.elfo_bienvenida = 3
	var novena := _crear(guion)
	novena.iniciar()
	assert_eq(novena.elfo_de_bienvenida(), novena.elfos[3])


func test_la_duracion_sobrante_de_un_paso_se_arrastra_al_siguiente() -> void:
	var novena := _crear(GuionDePrueba.corto())
	novena.iniciar()
	novena.avanzar(2.5)
	assert_eq(novena.indice_actual(), 1)
	novena.avanzar(1.4)
	assert_eq(novena.indice_actual(), 1, "al paso le quedaban 1.5 s")
	novena.avanzar(0.2)
	assert_eq(novena.indice_actual(), 2)


func test_reiniciar_la_novena_no_hereda_tiempo_del_ciclo_anterior() -> void:
	var novena := _crear(GuionDePrueba.corto())
	novena.iniciar()
	novena.avanzar(2.5)
	novena.iniciar()
	novena.avanzar(1.9)
	assert_eq(novena.indice_actual(), 0)


func test_saludar_en_la_pausa_no_hereda_el_tiempo_de_la_pausa() -> void:
	var novena := _crear(GuionDePrueba.corto())
	novena.iniciar()
	for i in 3:
		novena.avanzar(2.0)
	novena.avanzar(1.5)
	_zona(novena).call("interactuar")
	novena.avanzar(1.9)
	assert_eq(novena.indice_actual(), 2, "el villancico dura sus 2 s completos")
