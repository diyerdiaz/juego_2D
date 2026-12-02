extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/anio_nuevo.tscn")
const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")

var _evento: AnioNuevo


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _crear(fecha: Dictionary) -> AnioNuevo:
	var evento := ESCENA.instantiate() as AnioNuevo
	evento.fecha = fecha
	add_child_autofree(evento)
	evento.iniciar()
	return evento


func _fecha(anio: int, mes: int, dia: int) -> Dictionary:
	return {"year": anio, "month": mes, "day": dia}


func test_el_cielo_muestra_el_anio_calculado_de_la_fecha() -> void:
	_evento = _crear(_fecha(2027, 1, 1))
	var fuegos := _evento.get_node("Fuegos") as FuegosArtificiales
	assert_eq(fuegos.texto_en_el_cielo(), "2027")


func test_el_anio_cambia_con_la_fecha_sin_numeros_fijos() -> void:
	for anio: int in [2031, 2048, 2100]:
		var evento: AnioNuevo = _crear(_fecha(anio, 1, 1))
		assert_eq(evento.anio, anio)
		assert_eq((evento.get_node("Fuegos") as FuegosArtificiales).texto_en_el_cielo(), str(anio))


func test_lanzado_en_diciembre_muestra_el_anio_siguiente() -> void:
	_evento = _crear(_fecha(2026, 12, 1))
	assert_eq(_evento.anio, 2027)
	assert_eq((_evento.get_node("Fuegos") as FuegosArtificiales).texto_en_el_cielo(), "2027")


func test_hay_un_gran_despliegue_de_polvora_con_volcanes() -> void:
	_evento = _crear(_fecha(2027, 1, 1))
	var fuegos := _evento.get_node("Fuegos") as FuegosArtificiales
	assert_true(fuegos.activo)
	assert_gte(fuegos.volcanes_encendidos, 3)
	assert_gte(fuegos.datos.cohetes_por_segundo, 3.0)
	fuegos.avanzar(1.0)
	assert_gte(fuegos.cohetes_lanzados, 3)


func test_los_elfos_aparecen_junto_a_la_casa_y_aplauden() -> void:
	_evento = _crear(_fecha(2027, 1, 1))
	assert_eq(_evento.elfos.size(), 4)
	var casa := RegistroEventos.buscar(&"anio_nuevo").posicion
	for elfo: Elfo in _evento.elfos:
		assert_lt(elfo.position.distance_to(Vector2.ZERO), 120.0)
		assert_eq(elfo.animacion(), &"aplaudir")
	assert_gt(casa.distance_to(Vector2(-112, -64)), 0.0)
	assert_lt(casa.distance_to(Vector2(-112, -64)), 160.0, "junto a la casa")


func test_los_elfos_felicitan_con_el_anio_calculado() -> void:
	_evento = _crear(_fecha(2027, 1, 1))
	var dichos: Array[String] = []
	for _vuelta in 6:
		dichos.append(_evento.decir_siguiente().texto())
	assert_has(dichos, "¡Feliz año!")
	assert_has(dichos, "¡Feliz 2027!")


func test_el_texto_de_las_frases_no_lleva_el_anio_escrito_a_mano() -> void:
	_evento = _crear(_fecha(2027, 1, 1))
	for frase: String in _evento.celebracion.frases:
		assert_false(frase.contains("2027"), "la frase '%s' trae el año fijo" % frase)


func test_desde_la_vista_previa_el_anio_es_el_de_la_proxima_fecha() -> void:
	var granja := GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"anio_nuevo")
	(granja.get_node("GestorEventos") as GestorEventos).lanzar_vista_previa(datos)
	var evento := granja.get_node("AnioNuevo") as AnioNuevo
	var hoy: Dictionary = Time.get_date_dict_from_system()
	var es_primero_de_enero: bool = hoy["month"] as int == 1 and hoy["day"] as int == 1
	var esperado: int = (hoy["year"] as int) + (0 if es_primero_de_enero else 1)
	assert_eq(evento.anio, esperado)
	var fuegos := evento.get_node("Fuegos") as FuegosArtificiales
	assert_eq(fuegos.texto_en_el_cielo(), str(esperado))
	assert_eq(EstadoJuego.calendario.minutos_del_dia, 24 * 60, "a las 00:00 del día de juego")


func test_al_finalizar_apaga_la_polvora_y_termina() -> void:
	_evento = _crear(_fecha(2027, 1, 1))
	watch_signals(_evento)
	_evento.finalizar()
	assert_false((_evento.get_node("Fuegos") as FuegosArtificiales).activo)
	await wait_for_signal(_evento.evento_terminado, 3.0)
	assert_signal_emitted(_evento, "evento_terminado")
