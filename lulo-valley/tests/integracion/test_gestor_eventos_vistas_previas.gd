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


func test_una_vista_previa_retira_la_anterior_y_solo_queda_la_elegida() -> void:
	var otro: DatosEventoFestivo = _crear_datos(&"otro", 1, 1)
	_gestor.lanzar_vista_previa(_datos)
	_gestor.lanzar_vista_previa(otro)
	await wait_process_frames(2)
	assert_eq(_eventos_en_escena().size(), 1, "solo se ve el evento elegido")
	assert_false(_gestor.esta_activo(&"prueba"))
	assert_true(_gestor.esta_activo(&"otro"))
	(_eventos_en_escena()[0] as EventoDePrueba).terminar_ya()
	await wait_process_frames(2)
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())


func test_una_vista_previa_retira_los_eventos_que_ocurrian_de_verdad() -> void:
	var otro: DatosEventoFestivo = _crear_datos(&"otro", 1, 1)
	_gestor.eventos = [_datos, otro] as Array[DatosEventoFestivo]
	_poner_hora(HORA)
	assert_true(_gestor.esta_activo(&"prueba"), "el evento real está en marcha")
	_gestor.lanzar_vista_previa(otro)
	await wait_process_frames(2)
	assert_eq(_eventos_en_escena().size(), 1)
	assert_true(_gestor.esta_activo(&"otro"))


func test_una_vista_previa_oculta_los_residentes_de_otra_fecha() -> void:
	var residente: ResidenteDePrueba = _crear_residente(_datos)
	var otro: DatosEventoFestivo = _crear_datos(&"otro", 1, 1)
	_gestor.eventos = [_datos, otro] as Array[DatosEventoFestivo]
	_gestor.lanzar_vista_previa(otro)
	assert_eq(residente.reevaluaciones, 1, "el residente se reevalúa con la fecha del elegido")
	assert_eq(residente.ultima_fecha_efectiva, otro.proxima_fecha(Time.get_date_dict_from_system()))


func test_una_vista_previa_de_escena_cierra_la_previa_residente() -> void:
	var residente: ResidenteDePrueba = _crear_residente(_datos)
	var otro: DatosEventoFestivo = _crear_datos(&"otro", 1, 1)
	_gestor.eventos = [_datos, otro] as Array[DatosEventoFestivo]
	_gestor.lanzar_vista_previa(_datos)
	_gestor.lanzar_vista_previa(otro)
	EstadoJuego.calendario.dormir()
	_gestor.evaluar()
	await wait_seconds(EventoFestivo.DURACION_DESVANECIDO + 0.2)
	assert_eq(residente.ultima_fecha_efectiva, Time.get_date_dict_from_system())
	assert_eq(_eventos_en_escena().filter(_sigue_vivo).size(), 0)


func _sigue_vivo(nodo: Node) -> bool:
	return not nodo.is_queued_for_deletion()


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


func test_la_vista_previa_residente_retira_la_vista_previa_de_escena() -> void:
	var escena: DatosEventoFestivo = _crear_datos(&"escena", 12, 1)
	_crear_residente(_datos)
	_gestor.eventos = [_datos, escena] as Array[DatosEventoFestivo]
	_gestor.lanzar_vista_previa(escena)
	_gestor.lanzar_vista_previa(_datos)
	await wait_process_frames(2)
	assert_eq(_eventos_en_escena().size(), 0, "solo queda la novena residente")
	EstadoJuego.calendario.dormir()
	_gestor.evaluar()
	assert_true(TemporadaNavidad.fecha_forzada.is_empty())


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


class ResidenteDePrueba:
	extends Node
	var reevaluaciones: int = 0
	var fechas_vistas: Array[Dictionary] = []
	var ultima_fecha_efectiva: Dictionary = {}

	func reevaluar() -> void:
		reevaluaciones += 1
		fechas_vistas.append(TemporadaNavidad.fecha_forzada)
		ultima_fecha_efectiva = TemporadaNavidad.fecha_o_sistema()


func test_un_evento_real_que_termina_no_borra_la_fecha_forzada() -> void:
	_poner_hora(HORA)
	(_eventos_en_escena()[0] as EventoDePrueba).terminar_ya()
	await wait_process_frames(2)
	assert_eq(TemporadaNavidad.fecha_forzada, FECHA_DEL_EVENTO)


func test_al_terminar_la_vista_previa_los_residentes_vuelven_a_la_fecha_real() -> void:
	var residente: ResidenteDePrueba = _crear_residente(_datos)
	var otro: DatosEventoFestivo = _crear_datos(&"otro", 1, 1)
	_gestor.eventos = [_datos, otro] as Array[DatosEventoFestivo]
	_gestor.lanzar_vista_previa(otro)
	(_eventos_en_escena()[0] as EventoDePrueba).terminar_ya()
	await wait_process_frames(2)
	assert_eq(residente.reevaluaciones, 2)
	assert_eq(residente.ultima_fecha_efectiva, Time.get_date_dict_from_system())


func _crear_estacional(invertido: bool) -> Node2D:
	var objetivo := Node2D.new()
	var interruptor := InterruptorTemporada.new()
	interruptor.objetivo = objetivo
	interruptor.invertido = invertido
	objetivo.add_child(interruptor)
	_contenedor.add_child(objetivo)
	return objetivo


func test_la_vista_previa_de_diciembre_cambia_lo_estacional_aunque_la_fecha_no_lo_sea() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_DE_VERANO
	var adorno: Node2D = _crear_estacional(false)
	var cultivo: Node2D = _crear_estacional(true)
	assert_false(adorno.visible)
	assert_true(cultivo.visible)
	_gestor.lanzar_vista_previa(_datos)
	assert_true(adorno.visible, "el adorno aparece en la vista previa")
	assert_false(cultivo.visible, "el cultivo se oculta en la vista previa")


func test_la_vista_previa_de_un_evento_de_verano_retira_lo_estacional() -> void:
	var adorno: Node2D = _crear_estacional(false)
	var cultivo: Node2D = _crear_estacional(true)
	assert_true(adorno.visible)
	_gestor.lanzar_vista_previa(_crear_datos(&"verano", 7, 4))
	assert_false(adorno.visible, "fuera de temporada no hay adorno")
	assert_true(cultivo.visible, "fuera de temporada vuelve el cultivo")


func test_al_terminar_la_vista_previa_lo_estacional_se_reevalua() -> void:
	var adorno: Node2D = _crear_estacional(false)
	_gestor.lanzar_vista_previa(_datos)
	assert_true(adorno.visible)
	TemporadaNavidad.modo = TemporadaNavidad.Modo.DESACTIVADA
	(_eventos_en_escena()[0] as EventoDePrueba).terminar_ya()
	await wait_process_frames(2)
	assert_false(adorno.visible, "al soltar la fecha forzada se reevalúa")
