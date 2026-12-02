extends GutTest

const FICHA: DatosEventoFestivo = preload("res://datos/eventos/velitas.tres")
const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 7}
const ANOCHECER: int = 18 * 60


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func test_la_ficha_es_el_7_de_diciembre_al_anochecer() -> void:
	assert_true(FICHA.es_valido())
	assert_eq(FICHA.id, &"velitas")
	assert_eq(FICHA.mes, 12)
	assert_eq(FICHA.dia, 7)
	assert_eq(FICHA.hora_inicio_juego, ANOCHECER)
	assert_gt(FICHA.duracion_minutos, 0)


func test_la_ficha_esta_en_el_indice_y_en_el_menu() -> void:
	assert_not_null(RegistroEventos.buscar(&"velitas"))
	var ids: Array[StringName] = []
	for datos: DatosEventoFestivo in RegistroEventos.cargar_todos():
		ids.append(datos.id)
	assert_has(ids, &"velitas")


func test_el_gestor_las_lanza_el_7_de_diciembre_al_anochecer_y_no_antes() -> void:
	var contenedor := Node2D.new()
	add_child_autofree(contenedor)
	var gestor := GestorEventos.new()
	gestor.eventos = [FICHA] as Array[DatosEventoFestivo]
	contenedor.add_child(gestor)
	TemporadaNavidad.fecha_forzada = FECHA
	EstadoJuego.calendario.adelantar_a(ANOCHECER - 1)
	gestor.evaluar()
	assert_false(gestor.esta_activo(&"velitas"))
	EstadoJuego.calendario.adelantar_a(ANOCHECER)
	gestor.evaluar()
	assert_true(gestor.esta_activo(&"velitas"))
	var evento := contenedor.get_node_or_null("Velitas") as EventoVelitas
	assert_not_null(evento)
	assert_eq(evento.position, FICHA.posicion)
