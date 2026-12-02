extends GutTest

const MEDIANOCHE: int = 24 * 60
const AMANECER: int = 30 * 60
const CASA: Vector2 = Vector2(-112, -64)


func test_la_ficha_esta_en_el_indice_y_es_valida() -> void:
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"nochebuena")
	assert_not_null(datos, "falta nochebuena en indice_eventos.tres")
	assert_true(datos.es_valido())
	assert_eq(RegistroEventos.errores(RegistroEventos.cargar_todos()).size(), 0)


func test_ocurre_el_24_de_diciembre_a_medianoche() -> void:
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"nochebuena")
	assert_eq(datos.mes, 12)
	assert_eq(datos.dia, 24)
	assert_eq(datos.hora_inicio_juego, MEDIANOCHE)
	assert_true(datos.ocurre_en({"year": 2026, "month": 12, "day": 24}))
	assert_false(datos.ocurre_en({"year": 2026, "month": 12, "day": 25}))


func test_extiende_la_noche_mas_alla_del_amanecer() -> void:
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"nochebuena")
	assert_true(datos.extiende_la_noche())
	assert_gt(datos.extiende_noche_hasta, AMANECER)
	assert_eq(datos.duracion_minutos, 0, "termina cuando acaba la escena")


func test_se_instancia_junto_a_la_casa() -> void:
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"nochebuena")
	assert_eq(datos.posicion, CASA)
	assert_true(datos.escena.instantiate() is EventoNochebuena)


func test_sale_en_el_menu_f9_de_vistas_previas() -> void:
	var menu := preload("res://scenes/ui/menu_eventos.tscn").instantiate() as MenuEventos
	add_child_autofree(menu)
	menu.configurar(RegistroEventos.cargar_todos())
	menu.abrir()
	var textos: Array[String] = []
	for boton in menu.botones():
		textos.append(boton.text)
	menu.cerrar()
	assert_true(textos.any(func(texto: String) -> bool: return texto.contains("Nochebuena")))
