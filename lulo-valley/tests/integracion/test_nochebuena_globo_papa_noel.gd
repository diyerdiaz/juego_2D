extends BaseTestNochebuena

const PANTALLA: Vector2 = Vector2(960, 540)
const JUGADOR_EN_LA_GRANJA: Vector2 = Vector2(-48, 16)
const ZOOM_EN_LA_GRANJA: float = 3.0
const JUGADOR_EN_LA_DEMO: Vector2 = Vector2(-70, 4)
const ZOOM_EN_LA_DEMO: float = 2.2


func before_each() -> void:
	super.before_each()
	evento.position = RegistroEventos.buscar(&"nochebuena").posicion


func _vista(centro: Vector2, zoom: float) -> Rect2:
	var tamano: Vector2 = PANTALLA / zoom
	return Rect2(centro - tamano / 2.0, tamano)


func _rectangulo_del_globo() -> Rect2:
	var globo: GloboDialogo = evento.papa_noel.globo_actual()
	return (globo.get_node("Panel") as Control).get_global_rect()


func test_el_globo_de_papa_noel_cabe_entero_en_la_vista_de_la_camara() -> void:
	evento.iniciar()
	await esperar_a(
		func() -> bool: return evento.papa_noel != null and evento.papa_noel.globo_actual() != null
	)
	await wait_physics_frames(3)
	var globo: Rect2 = _rectangulo_del_globo()
	for vista: Rect2 in [
		_vista(JUGADOR_EN_LA_GRANJA, ZOOM_EN_LA_GRANJA), _vista(JUGADOR_EN_LA_DEMO, ZOOM_EN_LA_DEMO)
	]:
		assert_true(vista.encloses(globo), "globo %s fuera de la vista %s" % [globo, vista])
