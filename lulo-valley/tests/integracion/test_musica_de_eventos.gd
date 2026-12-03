extends GutTest

const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 1}
const IDS_FESTIVOS: Array[StringName] = [
	&"novena", &"velitas", &"alborada_diciembre", &"nochebuena", &"anio_nuevo"
]

var _contenedor: Node2D


func before_each() -> void:
	Sonido.detener_todo()
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = FECHA
	_contenedor = Node2D.new()
	add_child_autofree(_contenedor)


func after_each() -> void:
	Sonido.detener_todo()
	TemporadaNavidad.fecha_forzada = {}
	EstadoJuego.nueva_partida()


func _datos(musica: StringName) -> DatosEventoFestivo:
	var datos := DatosEventoFestivo.new()
	datos.id = &"prueba"
	datos.nombre = "Prueba"
	datos.mes = 12
	datos.dia = 1
	datos.hora_inicio_juego = 20 * 60
	datos.escena = EventoDePrueba.crear_escena()
	datos.musica = musica
	return datos


func _gestor_con(datos: DatosEventoFestivo) -> GestorEventos:
	var gestor := GestorEventos.new()
	gestor.eventos = [datos]
	_contenedor.add_child(gestor)
	return gestor


func _evento_en_escena() -> EventoFestivo:
	var eventos: Array[Node] = _contenedor.get_children().filter(
		func(nodo: Node) -> bool: return nodo is EventoDePrueba
	)
	return eventos[0] as EventoFestivo


func test_un_evento_sin_musica_no_la_pide() -> void:
	assert_eq(DatosEventoFestivo.new().musica, &"")
	var gestor: GestorEventos = _gestor_con(_datos(&""))
	gestor.lanzar_vista_previa(gestor.eventos[0])
	assert_false(Sonido.sonando_musica())


func test_la_musica_suena_mientras_el_evento_esta_activo() -> void:
	var gestor: GestorEventos = _gestor_con(_datos(&"villancico"))
	gestor.lanzar_vista_previa(gestor.eventos[0])
	assert_eq(Sonido.musica_actual(), &"villancico")
	_evento_en_escena().evento_terminado.emit()
	assert_false(Sonido.sonando_musica())


func test_la_musica_se_detiene_al_cambiar_el_dia() -> void:
	Sonido.musica_de_evento(_datos(&"villancico"))
	assert_true(Sonido.sonando_musica())
	EstadoJuego.calendario.dia += 1
	Sonido.revisar_musica_de_evento()
	assert_false(Sonido.sonando_musica())


func test_los_eventos_navidenos_traen_musica_de_villancico() -> void:
	var encontrados: Array[StringName] = []
	for datos: DatosEventoFestivo in RegistroEventos.cargar_todos():
		if datos.id in IDS_FESTIVOS:
			encontrados.append(datos.id)
			assert_eq(datos.musica, &"villancico", String(datos.id))
	assert_eq(encontrados.size(), IDS_FESTIVOS.size())
