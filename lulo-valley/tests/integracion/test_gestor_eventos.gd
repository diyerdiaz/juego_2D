extends GutTest

const HORA: int = 20 * 60
const POSICION: Vector2 = Vector2(120, 80)
const FECHA_DEL_EVENTO: Dictionary = {"year": 2026, "month": 12, "day": 1}
const FECHA_DE_VERANO: Dictionary = {"year": 2026, "month": 7, "day": 4}

var _contenedor: Node2D
var _gestor: GestorEventos
var _datos: DatosEventoFestivo


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA_DEL_EVENTO
	_datos = _crear_datos(&"prueba", 12, 1)
	_contenedor = Node2D.new()
	add_child_autofree(_contenedor)
	_gestor = _crear_gestor([_datos])


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _crear_datos(id: StringName, mes: int, dia: int) -> DatosEventoFestivo:
	var datos := DatosEventoFestivo.new()
	datos.id = id
	datos.nombre = "Evento %s" % id
	datos.mes = mes
	datos.dia = dia
	datos.hora_inicio_juego = HORA
	datos.escena = EventoDePrueba.crear_escena()
	datos.posicion = POSICION
	return datos


func _crear_gestor(lista: Array[DatosEventoFestivo]) -> GestorEventos:
	var gestor := GestorEventos.new()
	gestor.eventos = lista
	_contenedor.add_child(gestor)
	return gestor


func _eventos_en_escena() -> Array[Node]:
	return _contenedor.get_children().filter(
		func(nodo: Node) -> bool: return nodo is EventoDePrueba
	)


func _poner_hora(minutos: int) -> void:
	EstadoJuego.calendario.adelantar_a(minutos)
	_gestor.evaluar()


func test_no_se_dispara_antes_de_su_hora() -> void:
	_poner_hora(HORA - 1)
	assert_eq(_eventos_en_escena().size(), 0)


func test_se_dispara_en_su_fecha_y_a_su_hora() -> void:
	watch_signals(_gestor)
	_poner_hora(HORA)
	assert_eq(_eventos_en_escena().size(), 1)
	assert_signal_emitted(_gestor, "evento_iniciado")
	assert_true(_gestor.esta_activo(&"prueba"))


func test_el_evento_aparece_en_su_posicion_con_la_fecha_y_ya_iniciado() -> void:
	_poner_hora(HORA)
	var evento := _eventos_en_escena()[0] as EventoDePrueba
	assert_eq(evento.position, POSICION)
	assert_true(evento.iniciado)
	assert_eq(evento.fecha, FECHA_DEL_EVENTO)


func test_no_se_dispara_en_otra_fecha() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_DE_VERANO
	_poner_hora(HORA + 30)
	assert_eq(_eventos_en_escena().size(), 0)


func test_no_se_repite_el_mismo_dia_de_juego() -> void:
	_poner_hora(HORA)
	(_eventos_en_escena()[0] as EventoDePrueba).terminar_ya()
	await wait_process_frames(2)
	_poner_hora(HORA + 10)
	assert_eq(_eventos_en_escena().size(), 0, "ya ocurrió hoy")


func test_no_se_duplica_mientras_esta_en_marcha() -> void:
	_poner_hora(HORA)
	_poner_hora(HORA + 1)
	assert_eq(_eventos_en_escena().size(), 1)


func test_al_dia_siguiente_de_juego_puede_volver_a_ocurrir() -> void:
	_poner_hora(HORA)
	(_eventos_en_escena()[0] as EventoDePrueba).terminar_ya()
	await wait_process_frames(2)
	EstadoJuego.calendario.dormir()
	_poner_hora(HORA)
	assert_eq(_eventos_en_escena().size(), 1)


func test_se_libera_al_terminar() -> void:
	watch_signals(_gestor)
	_poner_hora(HORA)
	var evento := _eventos_en_escena()[0] as EventoDePrueba
	evento.terminar_ya()
	await wait_process_frames(2)
	assert_false(is_instance_valid(evento), "la escena se libera")
	assert_false(_gestor.esta_activo(&"prueba"))
	assert_signal_emitted(_gestor, "evento_finalizado")


func test_un_evento_con_duracion_se_cierra_al_cumplirse() -> void:
	_datos.duracion_minutos = 30
	_poner_hora(HORA)
	var evento := _eventos_en_escena()[0] as EventoDePrueba
	_poner_hora(HORA + 29)
	assert_false(evento.esta_terminando())
	_poner_hora(HORA + 30)
	assert_true(evento.esta_terminando())


func test_un_evento_con_duracion_no_arranca_si_ya_paso_su_ventana() -> void:
	_datos.duracion_minutos = 30
	_poner_hora(HORA + 31)
	assert_eq(_eventos_en_escena().size(), 0)


func test_dormir_cierra_los_eventos_en_marcha() -> void:
	_poner_hora(HORA)
	var evento := _eventos_en_escena()[0] as EventoDePrueba
	EstadoJuego.calendario.dormir()
	_gestor.evaluar()
	assert_true(evento.esta_terminando())


func test_varios_eventos_distintos_conviven() -> void:
	var otro: DatosEventoFestivo = _crear_datos(&"otro", 12, 1)
	var gestor: GestorEventos = _crear_gestor([otro])
	_poner_hora(HORA)
	gestor.evaluar()
	assert_eq(_eventos_en_escena().size(), 2)


func test_sin_lista_inyectada_el_gestor_carga_el_registro() -> void:
	var gestor := GestorEventos.new()
	_contenedor.add_child(gestor)
	assert_gte(gestor.eventos.size(), 1)
	assert_eq(gestor.eventos.size(), RegistroEventos.cargar_todos().size())


func test_la_vista_previa_lanza_el_evento_aunque_no_sea_su_dia_ni_su_hora() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_DE_VERANO
	_datos.mes = 1
	_datos.dia = 1
	_gestor.lanzar_vista_previa(_datos)
	assert_eq(_eventos_en_escena().size(), 1)
	assert_eq(EstadoJuego.calendario.minutos_del_dia, HORA, "adelanta el reloj a su hora")


func test_la_vista_previa_fuerza_la_proxima_fecha_del_evento_y_la_restaura() -> void:
	TemporadaNavidad.fecha_forzada = {}
	_datos.mes = 1
	_datos.dia = 1
	_gestor.lanzar_vista_previa(_datos)
	var fecha: Dictionary = TemporadaNavidad.fecha_o_sistema()
	assert_eq(fecha["month"] as int, 1)
	assert_eq(fecha["day"] as int, 1)
	assert_gt(fecha["year"] as int, 2000)
	assert_eq((_eventos_en_escena()[0] as EventoDePrueba).fecha, fecha)
	(_eventos_en_escena()[0] as EventoDePrueba).terminar_ya()
	await wait_process_frames(2)
	assert_true(TemporadaNavidad.fecha_forzada.is_empty(), "la fecha forzada se restaura")


func test_la_vista_previa_repetida_reemplaza_al_evento_en_marcha() -> void:
	_gestor.lanzar_vista_previa(_datos)
	var primero := _eventos_en_escena()[0] as EventoDePrueba
	_gestor.lanzar_vista_previa(_datos)
	await wait_process_frames(2)
	assert_false(is_instance_valid(primero))
	assert_eq(_eventos_en_escena().size(), 1)


func test_la_vista_previa_de_un_evento_residente_lo_reevalua_sin_instanciar() -> void:
	var residente: ResidenteDePrueba = _crear_residente(_datos)
	_gestor.lanzar_vista_previa(_datos)
	assert_eq(residente.reevaluaciones, 1)
	assert_eq(_eventos_en_escena().size(), 0)
	assert_eq(residente.fechas_vistas[0], TemporadaNavidad.fecha_forzada, "ve la fecha forzada")


func test_dos_vistas_previas_encadenadas_conservan_la_fecha_hasta_que_termine_la_ultima() -> void:
	var otro: DatosEventoFestivo = _crear_datos(&"otro", 12, 1)
	_gestor.lanzar_vista_previa(_datos)
	_gestor.lanzar_vista_previa(otro)
	var primero := _eventos_en_escena()[0] as EventoDePrueba
	var segundo := _eventos_en_escena()[1] as EventoDePrueba
	primero.terminar_ya()
	await wait_process_frames(2)
	assert_false(TemporadaNavidad.fecha_forzada.is_empty(), "la otra vista previa sigue activa")
	segundo.terminar_ya()
	await wait_process_frames(2)
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())


func test_reemplazar_una_vista_previa_no_borra_la_fecha_forzada() -> void:
	_gestor.lanzar_vista_previa(_datos)
	_gestor.lanzar_vista_previa(_datos)
	await wait_process_frames(2)
	assert_false(TemporadaNavidad.fecha_forzada.is_empty())
	(_eventos_en_escena()[0] as EventoDePrueba).terminar_ya()
	await wait_process_frames(2)
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())


func test_al_liberar_el_gestor_con_una_vista_previa_activa_restaura_la_fecha() -> void:
	_gestor.lanzar_vista_previa(_datos)
	assert_false(TemporadaNavidad.fecha_forzada.is_empty())
	_gestor.free()
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())


func test_al_liberar_el_gestor_sin_vista_previa_no_toca_la_fecha() -> void:
	_gestor.free()
	assert_eq(TemporadaNavidad.fecha_forzada, FECHA_DEL_EVENTO)


func test_la_vista_previa_residente_mantiene_la_fecha_y_bloquea_otros_eventos() -> void:
	var residente: ResidenteDePrueba = _crear_residente(_datos)
	var otro: DatosEventoFestivo = _crear_datos(&"otro", 12, 1)
	_gestor.eventos = [_datos, otro] as Array[DatosEventoFestivo]
	_gestor.lanzar_vista_previa(_datos)
	_gestor.evaluar()
	assert_eq(_eventos_en_escena().size(), 0, "con fecha forzada por la vista previa no hay otros")
	assert_eq(residente.reevaluaciones, 1)


func test_la_vista_previa_residente_termina_al_cambiar_el_dia_y_vuelve_a_la_fecha_real() -> void:
	var residente: ResidenteDePrueba = _crear_residente(_datos)
	_gestor.lanzar_vista_previa(_datos)
	EstadoJuego.calendario.dormir()
	_gestor.evaluar()
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())
	assert_eq(residente.reevaluaciones, 2, "se reevalúa con la fecha real")
	assert_eq(residente.ultima_fecha_efectiva, Time.get_date_dict_from_system())


func test_la_vista_previa_residente_termina_tras_su_duracion() -> void:
	_datos.duracion_minutos = 30
	var residente: ResidenteDePrueba = _crear_residente(_datos)
	_gestor.lanzar_vista_previa(_datos)
	_poner_hora(HORA + 29)
	assert_eq(residente.reevaluaciones, 1)
	_poner_hora(HORA + 30)
	assert_eq(residente.reevaluaciones, 2)
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())


func test_la_vista_previa_residente_no_borra_la_fecha_si_hay_otra_vista_previa_en_marcha() -> void:
	var escena: DatosEventoFestivo = _crear_datos(&"escena", 12, 1)
	_crear_residente(_datos)
	_gestor.lanzar_vista_previa(escena)
	_gestor.lanzar_vista_previa(_datos)
	EstadoJuego.calendario.dormir()
	_gestor.evaluar()
	assert_false(TemporadaNavidad.fecha_forzada.is_empty(), "la vista previa de escena sigue")


func test_un_evento_en_la_medianoche_no_se_repite_a_lo_largo_de_la_madrugada() -> void:
	_datos.hora_inicio_juego = 1440
	_poner_hora(1440)
	(_eventos_en_escena()[0] as EventoDePrueba).terminar_ya()
	await wait_process_frames(2)
	_poner_hora(1559)
	assert_eq(_eventos_en_escena().size(), 0, "no se repite en el mismo día de juego")


func _crear_residente(datos: DatosEventoFestivo) -> ResidenteDePrueba:
	var residente := ResidenteDePrueba.new()
	residente.name = "Residente"
	_contenedor.add_child(residente)
	datos.escena = null
	datos.nodo_residente = &"Residente"
	return residente


func test_elegir_en_el_menu_lanza_el_evento_en_vista_previa() -> void:
	var menu: MenuEventos = (
		(load("res://scenes/ui/menu_eventos.tscn") as PackedScene).instantiate() as MenuEventos
	)
	add_child_autofree(menu)
	_gestor.menu = menu
	_gestor.conectar_menu()
	menu.abrir()
	menu.elegir(_datos)
	assert_eq(_eventos_en_escena().size(), 1)
	assert_false(get_tree().paused, "el menú despausa antes de lanzar el evento")


class ResidenteDePrueba:
	extends Node
	var reevaluaciones: int = 0
	var fechas_vistas: Array[Dictionary] = []
	var ultima_fecha_efectiva: Dictionary = {}

	func reevaluar() -> void:
		reevaluaciones += 1
		fechas_vistas.append(TemporadaNavidad.fecha_forzada)
		ultima_fecha_efectiva = TemporadaNavidad.fecha_o_sistema()
