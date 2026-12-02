extends GutTest

const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const CARTEL: PackedScene = preload("res://scenes/ui/cartel_evento.tscn")
const HORA: int = 20 * 60
const FECHA_DEL_EVENTO: Dictionary = {"year": 2026, "month": 12, "day": 1}

var _contenedor: Node2D
var _cartel: CartelEvento
var _gestor: GestorEventos


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA_DEL_EVENTO
	_contenedor = Node2D.new()
	add_child_autofree(_contenedor)
	_cartel = CARTEL.instantiate() as CartelEvento
	add_child_autofree(_cartel)


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _ficha(id: StringName, mes: int, dia: int, residente: bool = false) -> DatosEventoFestivo:
	var datos := DatosEventoFestivo.new()
	datos.id = id
	datos.nombre = "Evento %s" % id
	datos.descripcion = "Mensaje de %s" % id
	datos.mes = mes
	datos.dia = dia
	datos.hora_inicio_juego = HORA
	if residente:
		datos.nodo_residente = &"Nadie"
	else:
		datos.escena = EventoDePrueba.crear_escena()
	return datos


func _crear_gestor(lista: Array[DatosEventoFestivo]) -> void:
	_gestor = GestorEventos.new()
	_gestor.eventos = lista
	_gestor.cartel = _cartel
	_contenedor.add_child(_gestor)


func test_al_empezar_un_evento_por_su_fecha_aparece_el_cartel() -> void:
	_crear_gestor([_ficha(&"uno", 12, 1)] as Array[DatosEventoFestivo])
	assert_false(_cartel.esta_visible())
	EstadoJuego.calendario.adelantar_a(HORA)
	_gestor.evaluar()
	assert_true(_cartel.esta_visible())
	assert_eq(_cartel.texto_nombre(), "Evento uno")
	assert_eq(_cartel.texto_fecha(), "1 de diciembre")
	assert_eq(_cartel.texto_descripcion(), "Mensaje de uno")


func test_la_vista_previa_muestra_el_cartel_con_la_fecha_del_evento() -> void:
	_crear_gestor([_ficha(&"uno", 12, 7)] as Array[DatosEventoFestivo])
	_gestor.lanzar_vista_previa(_gestor.eventos[0])
	assert_true(_cartel.esta_visible())
	assert_eq(_cartel.texto_fecha(), "7 de diciembre")


func test_la_vista_previa_de_un_residente_tambien_muestra_el_cartel() -> void:
	_crear_gestor([_ficha(&"res", 12, 16, true)] as Array[DatosEventoFestivo])
	_gestor.lanzar_vista_previa(_gestor.eventos[0])
	assert_true(_cartel.esta_visible())
	assert_eq(_cartel.texto_nombre(), "Evento res")


func test_al_elegir_otro_evento_el_cartel_nuevo_reemplaza_al_anterior() -> void:
	_crear_gestor([_ficha(&"uno", 12, 1), _ficha(&"dos", 12, 7)] as Array[DatosEventoFestivo])
	_gestor.lanzar_vista_previa(_gestor.eventos[0])
	_gestor.lanzar_vista_previa(_gestor.eventos[1])
	assert_eq(_cartel.texto_nombre(), "Evento dos")
	assert_eq(_cartel.texto_fecha(), "7 de diciembre")


func test_un_residente_en_su_fecha_real_y_hora_anuncia_su_cartel_una_vez_al_dia() -> void:
	_crear_gestor([_ficha(&"res", 12, 1, true)] as Array[DatosEventoFestivo])
	EstadoJuego.calendario.adelantar_a(HORA - 1)
	_gestor.evaluar()
	assert_false(_cartel.esta_visible(), "todavía no es su hora")
	EstadoJuego.calendario.adelantar_a(HORA)
	_gestor.evaluar()
	assert_true(_cartel.esta_visible())
	_cartel.ocultar()
	_gestor.evaluar()
	assert_false(_cartel.esta_visible(), "no se repite el mismo día de juego")


func test_la_granja_conecta_el_cartel_con_el_gestor() -> void:
	var granja := GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	var gestor := granja.get_node("GestorEventos") as GestorEventos
	assert_not_null(gestor.cartel)
	for datos: DatosEventoFestivo in gestor.eventos:
		gestor.lanzar_vista_previa(datos)
		assert_true(gestor.cartel.esta_visible(), "cartel de %s" % datos.id)
		assert_eq(gestor.cartel.texto_nombre(), datos.nombre)
		assert_eq(gestor.cartel.texto_fecha(), datos.texto_fecha())
		assert_eq(gestor.cartel.texto_descripcion(), datos.descripcion)


func _granja_con_menu() -> Node2D:
	var granja := GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	return granja


func _elegir_con_el_menu(granja: Node2D, datos: DatosEventoFestivo) -> CartelEvento:
	var menu := granja.get_node("MenuEventos") as MenuEventos
	menu.abrir()
	menu.elegir(datos)
	return granja.get_node("CartelEvento") as CartelEvento


func _verificar_cartel(cartel: CartelEvento, datos: DatosEventoFestivo) -> void:
	assert_true(cartel.esta_visible(), "cartel visible de %s" % datos.id)
	assert_eq(cartel.texto_nombre(), datos.nombre, datos.id)
	assert_eq(cartel.texto_fecha(), datos.texto_fecha(), datos.id)
	assert_eq(cartel.texto_descripcion(), datos.descripcion, datos.id)


func test_cada_ficha_del_indice_muestra_su_cartel_al_elegirla_con_f9() -> void:
	var indice := load(RegistroEventos.INDICE) as IndiceEventos
	assert_gt(indice.eventos.size(), 0)
	for datos: DatosEventoFestivo in indice.eventos:
		var granja: Node2D = _granja_con_menu()
		var cartel: CartelEvento = _elegir_con_el_menu(granja, datos)
		_verificar_cartel(cartel, datos)
		await wait_seconds(1.0)
		_verificar_cartel(cartel, datos)
		assert_eq(cartel.opacidad(), 1.0, "se ve completo: %s" % datos.id)
		granja.queue_free()
		await wait_process_frames(2)


func test_elegir_el_mismo_evento_dos_veces_vuelve_a_mostrar_el_cartel() -> void:
	var indice := load(RegistroEventos.INDICE) as IndiceEventos
	var granja: Node2D = _granja_con_menu()
	for datos: DatosEventoFestivo in indice.eventos:
		var cartel: CartelEvento = _elegir_con_el_menu(granja, datos)
		cartel.ocultar()
		_elegir_con_el_menu(granja, datos)
		_verificar_cartel(cartel, datos)
		await wait_seconds(0.8)
		_verificar_cartel(cartel, datos)
		assert_eq(cartel.opacidad(), 1.0, "se ve completo: %s" % datos.id)


func test_elegir_un_evento_tras_otro_muestra_siempre_el_ultimo() -> void:
	var granja: Node2D = _granja_con_menu()
	var gestor := granja.get_node("GestorEventos") as GestorEventos
	for datos: DatosEventoFestivo in gestor.eventos:
		var cartel: CartelEvento = _elegir_con_el_menu(granja, datos)
		_verificar_cartel(cartel, datos)
		await wait_seconds(0.3)
		_verificar_cartel(cartel, datos)


func test_el_cartel_ya_esta_en_pantalla_cuando_el_evento_empieza() -> void:
	_crear_gestor([_ficha(&"uno", 12, 1)] as Array[DatosEventoFestivo])
	EstadoJuego.calendario.adelantar_a(HORA)
	_gestor.evaluar()
	var evento := _contenedor.get_child(_contenedor.get_child_count() - 1) as EventoDePrueba
	assert_true(evento.iniciado)
	assert_true(evento.cartel_visible_al_iniciar)
