extends GutTest

const FECHA: Dictionary = {"year": 2026, "month": 12, "day": 1}
const IDS_FESTIVOS: Array[StringName] = [
	&"novena", &"novena_jose_maria", &"velitas", &"alborada_diciembre", &"nochebuena", &"anio_nuevo"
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


func _datos(musica: StringName, id: StringName = &"prueba") -> DatosEventoFestivo:
	var datos := DatosEventoFestivo.new()
	datos.id = id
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
	var musica := MusicaDeEventos.new()
	musica.al_iniciar(_datos(&"villancico"))
	assert_true(Sonido.sonando_musica())
	EstadoJuego.calendario.dormir()
	assert_false(Sonido.sonando_musica())


func test_liberar_el_gestor_apaga_la_musica() -> void:
	var gestor: GestorEventos = _gestor_con(_datos(&"villancico"))
	gestor.lanzar_vista_previa(gestor.eventos[0])
	assert_true(Sonido.sonando_musica())
	gestor.free()
	assert_false(Sonido.sonando_musica())


func test_retirar_un_evento_con_musica_la_apaga() -> void:
	var con_musica: DatosEventoFestivo = _datos(&"villancico", &"con_musica")
	var sin_musica: DatosEventoFestivo = _datos(&"", &"sin_musica")
	var gestor := GestorEventos.new()
	gestor.eventos = [con_musica, sin_musica]
	_contenedor.add_child(gestor)
	gestor.lanzar_vista_previa(con_musica)
	assert_true(Sonido.sonando_musica())
	gestor.lanzar_vista_previa(sin_musica)
	assert_false(Sonido.sonando_musica())


func test_con_eventos_superpuestos_la_musica_sigue_hasta_que_acaba_el_ultimo() -> void:
	var musica := MusicaDeEventos.new()
	var uno: DatosEventoFestivo = _datos(&"villancico", &"uno")
	var otro: DatosEventoFestivo = _datos(&"villancico", &"otro")
	musica.al_iniciar(uno)
	musica.al_iniciar(otro)
	musica.al_terminar(uno)
	assert_true(Sonido.sonando_musica())
	musica.al_terminar(otro)
	assert_false(Sonido.sonando_musica())


func test_terminar_un_evento_sin_musica_no_corta_la_de_otro() -> void:
	var musica := MusicaDeEventos.new()
	musica.al_iniciar(_datos(&"villancico", &"uno"))
	musica.al_terminar(_datos(&"", &"ajeno"))
	assert_true(Sonido.sonando_musica())


func test_el_villancico_se_importa_con_bucle() -> void:
	var flujo := Sonido.CATALOGO.musica(&"villancico") as AudioStreamOggVorbis
	assert_not_null(flujo)
	assert_true(flujo.loop)


func test_los_eventos_navidenos_traen_musica_de_villancico() -> void:
	var encontrados: Array[StringName] = []
	for datos: DatosEventoFestivo in RegistroEventos.cargar_todos():
		if datos.id in IDS_FESTIVOS:
			encontrados.append(datos.id)
			assert_eq(datos.musica, &"villancico", String(datos.id))
	assert_eq(encontrados.size(), IDS_FESTIVOS.size())
