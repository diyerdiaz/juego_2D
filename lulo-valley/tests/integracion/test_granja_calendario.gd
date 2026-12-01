extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const COLUMNAS: int = 6
const FILAS: int = 4
const LADO_CELDA: int = 32

var _granja: Node2D


func before_each() -> void:
	EstadoJuego.nueva_partida()
	_granja = ESCENA.instantiate() as Node2D
	add_child_autofree(_granja)


func after_each() -> void:
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func test_la_granja_tiene_reloj_transicion_y_cama() -> void:
	assert_not_null(_granja.get_node("RelojMundo") as RelojMundo)
	assert_not_null(_granja.get_node("TransicionDormir") as TransicionDormir)
	assert_not_null(_granja.get_node("Cama") as Cama)


func test_el_hud_de_la_granja_muestra_el_calendario() -> void:
	var etiqueta := _granja.get_node("HUD/%EtiquetaCalendario") as Label
	assert_eq(etiqueta.text, "Día 1 · 06:00 · Lluvias")
	EstadoJuego.calendario.avanzar(30.0)
	assert_eq(etiqueta.text, "Día 1 · 06:30 · Lluvias")


func test_la_cama_esta_fuera_del_campo_de_cultivo() -> void:
	var campo := _granja.get_node("CampoCultivo") as Node2D
	var cama := _granja.get_node("Cama") as Cama
	var area_campo := Rect2(campo.position, Vector2(COLUMNAS, FILAS) * LADO_CELDA)
	var area_cama := Rect2(cama.position - Vector2(16, 32), Vector2(32, 64))
	assert_false(area_campo.intersects(area_cama))


func test_dormir_en_la_granja_avanza_las_parcelas() -> void:
	var transicion := _granja.get_node("TransicionDormir") as TransicionDormir
	transicion.duracion_fundido = 0.05
	transicion.duracion_texto = 0.05
	var vista := _granja.get_node("CampoCultivo").get_child(0) as ParcelaVista
	vista.parcela.preparar()
	vista.parcela.sembrar(EstadoJuego.CULTIVO_INICIAL)
	vista.parcela.regar()
	assert_true(vista.parcela.humeda)
	BusEventos.dormir_solicitado.emit()
	await wait_for_signal(transicion.transicion_terminada, 3.0)
	assert_false(vista.parcela.humeda, "la tierra se secó al pasar el día")
	assert_eq((_granja.get_node("HUD/%EtiquetaCalendario") as Label).text, "Día 2 · 06:00 · Lluvias")
