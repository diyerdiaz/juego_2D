extends BaseTestNochebuena

const ESCENA_CARTEL: PackedScene = preload("res://scenes/ui/cartel_evento.tscn")
const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const DURACION_CARTEL: float = 0.6
const ESPERA_CARTEL: float = 3.0

var _cartel: CartelEvento


func _preparar_cartel() -> void:
	_cartel = ESCENA_CARTEL.instantiate() as CartelEvento
	_cartel.duracion_total = DURACION_CARTEL
	add_child_autofree(_cartel)
	evento.cartel = _cartel
	_cartel.mostrar(RegistroEventos.buscar(&"nochebuena"))


func _hay_papa_noel() -> bool:
	return evento.papa_noel != null


func test_sin_cartel_papa_noel_llega_enseguida() -> void:
	evento.iniciar()
	assert_not_null(evento.papa_noel)


func test_con_el_cartel_en_pantalla_papa_noel_aun_no_llega() -> void:
	_preparar_cartel()
	evento.iniciar()
	assert_null(evento.papa_noel)
	await wait_seconds(DURACION_CARTEL / 2.0)
	assert_null(evento.papa_noel)
	assert_true(_cartel.esta_visible())


func test_papa_noel_llega_cuando_el_cartel_ya_se_quito_del_todo() -> void:
	_preparar_cartel()
	evento.iniciar()
	await wait_until(_hay_papa_noel, ESPERA_CARTEL)
	assert_not_null(evento.papa_noel)
	assert_false(_cartel.esta_visible())
	assert_eq(_cartel.opacidad(), 0.0)


func test_papa_noel_no_llega_ni_en_el_ultimo_cuadro_del_cartel() -> void:
	_preparar_cartel()
	evento.iniciar()
	while _cartel.esta_visible() and not _hay_papa_noel():
		await get_tree().process_frame
	assert_false(_hay_papa_noel() and _cartel.esta_visible())


func test_si_el_evento_termina_con_el_cartel_visible_papa_noel_no_aparece() -> void:
	_preparar_cartel()
	evento.iniciar()
	evento.finalizar()
	await wait_seconds(DURACION_CARTEL + 0.3)
	assert_null(evento.papa_noel)


func test_en_la_granja_con_vista_previa_el_cartel_va_primero() -> void:
	var granja := GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	var cartel := granja.get_node("CartelEvento") as CartelEvento
	cartel.duracion_total = DURACION_CARTEL
	var gestor := granja.get_node("GestorEventos") as GestorEventos
	gestor.lanzar_vista_previa(RegistroEventos.buscar(&"nochebuena"))
	var nochebuena: EventoNochebuena = (
		granja.get_children().filter(func(n: Node) -> bool: return n is EventoNochebuena).front()
		as EventoNochebuena
	)
	assert_true(cartel.esta_visible())
	assert_null(nochebuena.papa_noel)
	await wait_until(func() -> bool: return nochebuena.papa_noel != null, ESPERA_CARTEL)
	assert_false(cartel.esta_visible())


func _trineos(raiz: Node) -> Array[Node]:
	return raiz.find_children("*", "TrineoPapaNoel", true, false).filter(
		func(nodo: Node) -> bool: return not nodo.is_queued_for_deletion()
	)


func test_con_el_cartel_ya_oculto_papa_noel_llega_al_instante() -> void:
	_cartel = ESCENA_CARTEL.instantiate() as CartelEvento
	add_child_autofree(_cartel)
	evento.cartel = _cartel
	evento.iniciar()
	assert_not_null(evento.papa_noel)


func test_si_otro_mostrar_reemplaza_al_cartel_papa_noel_llega_una_vez_al_final() -> void:
	_preparar_cartel()
	evento.iniciar()
	await wait_seconds(DURACION_CARTEL / 2.0)
	_cartel.mostrar(RegistroEventos.buscar(&"velitas"))
	await wait_seconds(DURACION_CARTEL * 0.75)
	assert_null(evento.papa_noel, "el segundo cartel sigue en pantalla")
	await wait_until(_hay_papa_noel, ESPERA_CARTEL)
	assert_false(_cartel.esta_visible())
	await wait_seconds(DURACION_CARTEL)
	assert_eq(_trineos(evento).size(), 1)


func test_si_el_evento_se_libera_con_el_cartel_visible_no_pasa_nada_al_ocultarse() -> void:
	_preparar_cartel()
	evento.iniciar()
	evento.free()
	_cartel.ocultar()
	await wait_frames(2)
	assert_eq(_trineos(self).size(), 0)


func test_f9_dos_veces_seguidas_deja_un_solo_papa_noel() -> void:
	var granja := GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	(granja.get_node("CartelEvento") as CartelEvento).duracion_total = DURACION_CARTEL
	var gestor := granja.get_node("GestorEventos") as GestorEventos
	var ficha: DatosEventoFestivo = RegistroEventos.buscar(&"nochebuena")
	gestor.lanzar_vista_previa(ficha)
	await wait_seconds(DURACION_CARTEL / 3.0)
	gestor.lanzar_vista_previa(ficha)
	await wait_until(func() -> bool: return _trineos(granja).size() > 0, ESPERA_CARTEL)
	await wait_seconds(DURACION_CARTEL)
	assert_eq(_trineos(granja).size(), 1)
