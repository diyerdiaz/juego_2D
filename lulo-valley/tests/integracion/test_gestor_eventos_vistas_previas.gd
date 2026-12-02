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


class ResidenteDePrueba:
	extends Node
	var reevaluaciones: int = 0
	var fechas_vistas: Array[Dictionary] = []
	var ultima_fecha_efectiva: Dictionary = {}

	func reevaluar() -> void:
		reevaluaciones += 1
		fechas_vistas.append(TemporadaNavidad.fecha_forzada)
		ultima_fecha_efectiva = TemporadaNavidad.fecha_o_sistema()
