extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/nochebuena.tscn")
const SEGUNDOS_POR_MINUTO_DE_JUEGO: float = 60.0 / Calendario.MINUTOS_JUEGO_POR_SEGUNDO_REAL / 60.0


func test_la_noche_se_extiende_hasta_el_amanecer_mas_un_margen_con_nombre() -> void:
	var ficha: DatosEventoFestivo = RegistroEventos.buscar(&"nochebuena")
	var esperado: int = PersecucionRegalos.MINUTO_AMANECER + PersecucionRegalos.MARGEN_TRAS_AMANECER
	assert_eq(ficha.extiende_noche_hasta, esperado)


func test_la_ceremonia_de_los_elfos_cabe_en_el_margen_tras_el_amanecer() -> void:
	var evento := ESCENA.instantiate() as EventoNochebuena
	add_child_autofree(evento)
	var minutos: float = evento.duracion_nominal_ceremonia() * SEGUNDOS_POR_MINUTO_DE_JUEGO
	assert_gt(minutos, 0.0)
	assert_lt(minutos, float(PersecucionRegalos.MARGEN_TRAS_AMANECER), "no cabe en el margen")


func test_la_duracion_nominal_crece_con_el_tiempo_de_lectura_de_cada_globo() -> void:
	var evento := ESCENA.instantiate() as EventoNochebuena
	add_child_autofree(evento)
	var antes: float = evento.duracion_nominal_ceremonia()
	evento.duracion_minima_globo += 10.0
	assert_gt(evento.duracion_nominal_ceremonia(), antes)
