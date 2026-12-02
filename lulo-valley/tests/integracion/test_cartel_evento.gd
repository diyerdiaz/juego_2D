extends GutTest

const ESCENA: PackedScene = preload("res://scenes/ui/cartel_evento.tscn")
const HUD: PackedScene = preload("res://scenes/ui/hud.tscn")
const DURACION_CORTA: float = 0.6
const ESPERA: float = 3.0
const ALTO_DE_LA_BARRA_DEL_HUD: float = 64.0
const CAPA_DEL_MENU: int = 90

var _cartel: CartelEvento


func before_each() -> void:
	_cartel = ESCENA.instantiate() as CartelEvento
	add_child_autofree(_cartel)


func _ficha(nombre: String, descripcion: String, dia: int = 7) -> DatosEventoFestivo:
	var datos := DatosEventoFestivo.new()
	datos.id = &"prueba"
	datos.nombre = nombre
	datos.descripcion = descripcion
	datos.mes = 12
	datos.dia = dia
	return datos


func test_empieza_oculto() -> void:
	assert_false(_cartel.esta_visible())


func test_dura_unos_seis_segundos_por_defecto() -> void:
	assert_eq(_cartel.duracion_total, CartelEvento.DURACION_TOTAL)
	assert_eq(CartelEvento.DURACION_TOTAL, 6.0)


func test_muestra_la_fecha_el_nombre_y_el_mensaje() -> void:
	_cartel.mostrar(_ficha("Día de las velitas", "Se encienden velitas."))
	assert_true(_cartel.esta_visible())
	assert_eq(_cartel.texto_fecha(), "7 de diciembre")
	assert_eq(_cartel.texto_nombre(), "Día de las velitas")
	assert_eq(_cartel.texto_descripcion(), "Se encienden velitas.")


func test_aparece_suavemente_sin_golpe() -> void:
	_cartel.mostrar(_ficha("A", "b"))
	assert_lt(_cartel.opacidad(), 1.0)
	await wait_until(func() -> bool: return _cartel.opacidad() >= 1.0, ESPERA)
	assert_eq(_cartel.opacidad(), 1.0)


func test_se_desvanece_y_se_oculta_solo() -> void:
	_cartel.duracion_total = DURACION_CORTA
	_cartel.mostrar(_ficha("A", "b"))
	await wait_until(func() -> bool: return not _cartel.esta_visible(), ESPERA)
	assert_false(_cartel.esta_visible())


func test_un_cartel_nuevo_reemplaza_al_que_esta_visible() -> void:
	_cartel.mostrar(_ficha("Primero", "uno"))
	_cartel.mostrar(_ficha("Segundo", "dos", 24))
	assert_eq(_cartel.texto_nombre(), "Segundo")
	assert_eq(_cartel.texto_fecha(), "24 de diciembre")
	assert_true(_cartel.esta_visible())


func test_el_cartel_nuevo_no_se_oculta_con_el_tiempo_del_anterior() -> void:
	_cartel.duracion_total = DURACION_CORTA
	_cartel.mostrar(_ficha("Primero", "uno"))
	await wait_seconds(DURACION_CORTA * 0.6)
	_cartel.mostrar(_ficha("Segundo", "dos"))
	await wait_seconds(DURACION_CORTA * 0.6)
	assert_true(_cartel.esta_visible(), "el tiempo del primero no debe ocultar al segundo")


func test_un_evento_de_rango_muestra_el_rango() -> void:
	var datos: DatosEventoFestivo = _ficha("Novena de aguinaldos", "x", 16)
	datos.dia_fin = 24
	_cartel.mostrar(datos)
	assert_eq(_cartel.texto_fecha(), "16 al 24 de diciembre")


func test_no_bloquea_el_juego_ni_el_raton() -> void:
	_cartel.mostrar(_ficha("A", "b"))
	assert_false(get_tree().paused)
	assert_eq(_cartel.filtro_de_raton(), Control.MOUSE_FILTER_IGNORE)


func test_va_por_encima_del_hud_y_por_debajo_del_menu() -> void:
	var hud := HUD.instantiate() as CanvasLayer
	add_child_autofree(hud)
	assert_gt(_cartel.layer, hud.layer)
	assert_lt(_cartel.layer, CAPA_DEL_MENU)


func test_el_fondo_es_casi_opaco_para_leerse_sobre_la_pirotecnia() -> void:
	assert_gte(_cartel.opacidad_del_fondo(), 0.9)


func test_no_tapa_la_barra_del_hud() -> void:
	assert_gte(_cartel.borde_superior(), ALTO_DE_LA_BARRA_DEL_HUD)


func test_avisa_con_ocultado_cuando_se_quita_del_todo() -> void:
	_cartel.duracion_total = DURACION_CORTA
	watch_signals(_cartel)
	_cartel.mostrar(_ficha("Evento", "Mensaje"))
	assert_signal_not_emitted(_cartel, "ocultado")
	await wait_for_signal(_cartel.ocultado, ESPERA)
	assert_signal_emit_count(_cartel, "ocultado", 1)
	assert_false(_cartel.esta_visible())
	assert_eq(_cartel.opacidad(), 0.0)


func test_ocultar_a_mano_tambien_avisa() -> void:
	_cartel.mostrar(_ficha("Evento", "Mensaje"))
	watch_signals(_cartel)
	_cartel.ocultar()
	assert_signal_emit_count(_cartel, "ocultado", 1)


func test_ocultar_con_el_cartel_ya_oculto_no_avisa() -> void:
	watch_signals(_cartel)
	_cartel.ocultar()
	assert_signal_not_emitted(_cartel, "ocultado")
