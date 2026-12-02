extends GutTest

const ESCENA: PackedScene = preload("res://scenes/eventos/alborada_diciembre.tscn")
const GRANJA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const BRINDIS: Array[String] = ["¡Salud!", "¡Llegó diciembre!", "¡Que viva la alborada!"]

var _alborada: AlboradaDiciembre


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.fecha_forzada = {"year": 2026, "month": 12, "day": 1}
	_alborada = ESCENA.instantiate() as AlboradaDiciembre
	_alborada.fecha = {"year": 2026, "month": 12, "day": 1}
	add_child_autofree(_alborada)
	_alborada.iniciar()


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func test_hay_cuatro_elfos_alrededor_de_una_mesa() -> void:
	assert_eq(_alborada.elfos.size(), 4)
	var mesa := _alborada.get_node("Mesa") as Node2D
	for elfo: Elfo in _alborada.elfos:
		var distancia: float = elfo.position.distance_to(mesa.position)
		assert_between(distancia, 20.0, 60.0, "el elfo está junto a la mesa")


func test_la_mesa_de_los_elfos_tiene_su_textura_de_cervezas() -> void:
	var sprite := _alborada.get_node("Mesa/Sprite2D") as Sprite2D
	assert_eq(sprite.texture.get_size(), Vector2(48, 32))


func test_los_elfos_esperan_quietos_su_cerveza() -> void:
	for elfo: Elfo in _alborada.elfos:
		assert_eq(elfo.animacion(), &"quieto")


func test_la_polvora_espera_a_que_el_reto_se_complete() -> void:
	var fuegos := _alborada.get_node("Fuegos") as FuegosArtificiales
	assert_false(fuegos.activo)


func test_los_elfos_dicen_los_brindis_que_vienen_de_los_datos() -> void:
	var dichos: Array[String] = []
	for _vuelta in 6:
		var globo: GloboDialogo = _alborada.decir_siguiente()
		dichos.append(globo.texto())
	for brindis: String in BRINDIS:
		assert_has(dichos, brindis)
	for frase: String in dichos:
		assert_has(_alborada.celebracion.frases, frase)


func test_cada_frase_la_dice_un_elfo_distinto_por_turnos() -> void:
	var primero: GloboDialogo = _alborada.decir_siguiente()
	var segundo: GloboDialogo = _alborada.decir_siguiente()
	assert_ne(primero.get_parent(), segundo.get_parent())


func test_ya_no_hay_zona_de_brindis_sino_una_zona_de_entrega() -> void:
	assert_null(_alborada.get_node_or_null("ZonaBrindis"))
	var zona := _alborada.get_node("ZonaEntrega") as ZonaEntrega
	assert_true(zona.is_in_group(&"interactuables"))


func test_finalizar_apaga_la_polvora_y_avisa_al_terminar() -> void:
	watch_signals(_alborada)
	(_alborada.get_node("Fuegos") as FuegosArtificiales).iniciar_espectaculo()
	_alborada.finalizar()
	assert_false((_alborada.get_node("Fuegos") as FuegosArtificiales).activo)
	await wait_for_signal(_alborada.evento_terminado, 3.0)
	assert_signal_emitted(_alborada, "evento_terminado")


func test_el_evento_esta_en_el_claro_fuera_del_lote_y_lejos_de_la_novena() -> void:
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"alborada_diciembre")
	var lote: Rect2 = Rect2(MedidasMundo.a_pixeles(Rect2i(-6, -4, 14, 10)))
	assert_false(lote.has_point(datos.posicion), "fuera del lote")
	var novena: DatosEventoFestivo = RegistroEventos.buscar(&"novena")
	assert_gt(datos.posicion.distance_to(novena.posicion), 150.0, "no encima de la novena")


func test_el_claro_esta_libre_de_arboles_y_cerca_del_sendero() -> void:
	var granja := GRANJA.instantiate() as Node2D
	add_child_autofree(granja)
	var datos: DatosEventoFestivo = RegistroEventos.buscar(&"alborada_diciembre")
	for nombre: String in ["BosqueEste", "BosqueNorte"]:
		for estorbo: Node in granja.get_node(nombre).get_children():
			var distancia: float = (estorbo as Node2D).position.distance_to(datos.posicion)
			assert_gt(distancia, 60.0, "un árbol o roca invade el claro")
	var sendero := granja.get_node("Sendero") as Sendero
	var cerca: float = INF
	for tramo: Rect2i in sendero.tramos:
		var rect: Rect2 = Rect2(MedidasMundo.a_pixeles(tramo))
		cerca = minf(
			cerca, rect.get_center().distance_to(datos.posicion) - rect.size.length() / 2.0
		)
	assert_lt(cerca, 160.0, "junto al sendero")
