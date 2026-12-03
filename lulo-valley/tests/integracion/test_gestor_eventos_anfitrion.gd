extends GutTest
## Un evento puede apoyarse en un nodo residente de la granja (su anfitrión): el gestor se lo
## entrega antes de iniciar, y queda nulo cuando la ficha no pide ninguno.

const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 16}

var _contenedor: Node2D
var _gestor: GestorEventos
var _datos: DatosEventoFestivo
var _residente: Node2D


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA
	_datos = DatosEventoFestivo.new()
	_datos.id = &"con_anfitrion"
	_datos.nombre = "Con anfitrión"
	_datos.mes = 12
	_datos.dia = 16
	_datos.escena = EventoDePrueba.crear_escena()
	_contenedor = Node2D.new()
	add_child_autofree(_contenedor)
	_residente = Node2D.new()
	_residente.name = "Residente"
	_contenedor.add_child(_residente)
	_gestor = GestorEventos.new()
	_gestor.eventos = [_datos]
	_contenedor.add_child(_gestor)


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _evento() -> EventoDePrueba:
	for hijo: Node in _contenedor.get_children():
		if hijo is EventoDePrueba:
			return hijo as EventoDePrueba
	return null


func test_la_ficha_no_pide_anfitrion_por_defecto() -> void:
	assert_eq(_datos.nodo_anfitrion, &"")
	assert_false(_datos.tiene_anfitrion())


func test_con_el_nombre_en_la_ficha_el_evento_recibe_al_residente() -> void:
	_datos.nodo_anfitrion = &"Residente"
	assert_true(_datos.tiene_anfitrion())
	_gestor.lanzar_vista_previa(_datos)
	assert_eq(_evento().anfitrion, _residente)


func test_el_anfitrion_ya_esta_asignado_cuando_el_evento_inicia() -> void:
	_datos.nodo_anfitrion = &"Residente"
	_gestor.lanzar_vista_previa(_datos)
	assert_eq(_evento().anfitrion_al_iniciar, _residente)


func test_sin_nombre_en_la_ficha_el_anfitrion_es_nulo() -> void:
	_gestor.lanzar_vista_previa(_datos)
	assert_null(_evento().anfitrion)


func test_un_nombre_que_no_existe_deja_el_anfitrion_nulo() -> void:
	_datos.nodo_anfitrion = &"NoExiste"
	_gestor.lanzar_vista_previa(_datos)
	assert_null(_evento().anfitrion)
