extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const PASTO: Texture2D = preload("res://assets/sprites/pasto.png")
const PASTO_NEVADO: Texture2D = preload("res://assets/sprites/navidad/pasto_nevado.png")
const SENDERO: Texture2D = preload("res://assets/sprites/sendero.png")
const SENDERO_NEVADO: Texture2D = preload("res://assets/sprites/navidad/sendero_nevado.png")
const ARBOLES_NEVADOS: Array[Texture2D] = [
	preload("res://assets/sprites/navidad/arbol_nevado.png"),
	preload("res://assets/sprites/navidad/arbol_2_nevado.png"),
]
const ARBUSTO_NEVADO: Texture2D = preload("res://assets/sprites/navidad/arbusto_nevado.png")
const ARBUSTO: Texture2D = preload("res://assets/sprites/arbusto.png")
const SUELOS_DE_TIERRA: Array[Texture2D] = [
	preload("res://assets/sprites/tierra_sin_preparar.png"),
	preload("res://assets/sprites/tierra_preparada_seca.png"),
	preload("res://assets/sprites/tierra_preparada_humeda.png"),
]
const LADO: int = MedidasMundo.LADO_BALDOSA
const VELOCIDAD_DE_PRUEBA: float = 220.0
const LLEGADA: float = 4.0
const MAX_FRAMES_POR_TRAMO: int = 240
const HUELLA: float = 8.0
const ANCHO_MUNECO: float = 32.0
const ALTO_MUNECO: float = 48.0
const ANCHO_ARBOL: float = 48.0
const ALTO_ARBOL: float = 80.0
const MARGEN_NOVENA: Rect2 = Rect2(-90, -70, 180, 150)
const RUTA_CASA_A_NOVENA: Array[Vector2] = [
	Vector2(-112, 24),
	Vector2(190, 24),
	Vector2(190, -48),
	Vector2(420, -48),
	Vector2(560, -48),
]


func before_each() -> void:
	EstadoJuego.nueva_partida()


func after_each() -> void:
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	EstadoJuego.nueva_partida()


func _granja(modo: TemporadaNavidad.Modo) -> Node2D:
	TemporadaNavidad.modo = modo
	var granja := ESCENA.instantiate() as Node2D
	add_child_autofree(granja)
	return granja


func _navidad() -> Node2D:
	return _granja(TemporadaNavidad.Modo.ACTIVADA)


func _sin_navidad() -> Node2D:
	return _granja(TemporadaNavidad.Modo.DESACTIVADA)


func _ir_a(jugador: Jugador, destino: Vector2) -> bool:
	for i: int in MAX_FRAMES_POR_TRAMO:
		var falta: Vector2 = destino - jugador.global_position
		if falta.length() < LLEGADA:
			jugador.entrada_externa = Vector2.ZERO
			return true
		jugador.entrada_externa = falta.normalized()
		await wait_physics_frames(1)
	jugador.entrada_externa = Vector2.ZERO
	return false


func _rect_de_muneco(nodo: Node2D) -> Rect2:
	var base: Vector2 = nodo.global_position
	return Rect2(base.x - ANCHO_MUNECO / 2.0, base.y - ALTO_MUNECO, ANCHO_MUNECO, ALTO_MUNECO)


func _rect_del_arbol(nodo: Node2D) -> Rect2:
	var base: Vector2 = nodo.global_position
	return Rect2(base.x - ANCHO_ARBOL / 2.0, base.y - ALTO_ARBOL, ANCHO_ARBOL, ALTO_ARBOL)


func _huella(rect: Rect2) -> Rect2:
	return Rect2(rect.position.x, rect.end.y - HUELLA, rect.size.x, HUELLA)


func _rects_de_decoracion(granja: Node2D) -> Dictionary:
	var decoracion := granja.get_node("DecoracionNavidad") as Node2D
	return {
		"ArbolNavidad": _rect_del_arbol(decoracion.get_node("ArbolNavidad") as Node2D),
		"MunecoNieve": _rect_de_muneco(decoracion.get_node("MunecoNieve") as Node2D),
		"PapaNoel": _rect_de_muneco(decoracion.get_node("PapaNoel") as Node2D),
		"MunecoNieveChico": _rect_de_muneco(decoracion.get_node("MunecoNieveChico") as Node2D),
	}


func _rect_de_zona(zona: Area2D) -> Rect2:
	var forma := zona.get_node("CollisionShape2D") as CollisionShape2D
	var tamano: Vector2 = (forma.shape as RectangleShape2D).size
	return Rect2(forma.global_position - tamano / 2.0, tamano)


func _arboles_y_arbustos(granja: Node2D) -> Array[Decorado]:
	var encontrados: Array[Decorado] = []
	for nombre: String in ["BosqueNorte", "BosqueEste"]:
		for hijo: Node in granja.get_node(nombre).get_children():
			if hijo is Decorado:
				encontrados.append(hijo as Decorado)
	return encontrados


# --- Navidad ACTIVADA ------------------------------------------------------------------


func test_con_navidad_activada_la_decoracion_el_clima_y_la_novena_se_ven() -> void:
	var granja := _navidad()
	for pieza: Node in granja.get_node("DecoracionNavidad").get_children():
		assert_true((pieza as Node2D).visible, "%s se ve" % pieza.name)
	assert_true((granja.get_node("Jugador/Camera2D/ClimaNavidad") as Node2D).visible)
	var novena := granja.get_node("Novena") as Novena
	assert_true(novena.visible)
	assert_true(novena.esta_activa())
	assert_eq(novena.elfos.size(), 6)


func test_la_decoracion_va_en_la_casa_y_despues_de_ella_en_el_arbol() -> void:
	var granja := _navidad()
	var casa := granja.get_node("Casa") as Node2D
	var decoracion := granja.get_node("DecoracionNavidad") as Node2D
	assert_eq(decoracion.position, casa.position)
	assert_gt(decoracion.get_index(), casa.get_index())
	assert_eq(decoracion.get_parent(), granja)


func test_el_clima_es_hijo_de_la_camara_del_jugador() -> void:
	var granja := _navidad()
	var clima := granja.get_node("Jugador/Camera2D/ClimaNavidad") as ClimaNavidad
	assert_true(clima.get_parent() is Camera2D)


func test_la_decoracion_no_tapa_la_puerta_ni_el_campo_ni_el_caballo_ni_el_porton() -> void:
	var granja := _navidad()
	var puerta: Rect2 = _rect_de_zona(granja.get_node("Casa/Puerta") as Area2D)
	var campo := granja.get_node("CampoCultivo") as CampoCultivo
	var rect_campo := Rect2(campo.global_position, Vector2(campo.columnas, campo.filas) * LADO)
	var caballo := granja.get_node("Caballo") as Node2D
	var rect_caballo := Rect2(caballo.global_position - Vector2(24, 40), Vector2(48, 56))
	var cerramiento := granja.get_node("Cerramiento") as Cerramiento
	var interior: Rect2 = Rect2(MedidasMundo.a_pixeles(cerramiento.area)).grow(-LADO)
	var rects_porton: Array[Rect2] = []
	for baldosa: Vector2i in cerramiento.baldosas_porton():
		rects_porton.append(Rect2(Vector2(baldosa * LADO), Vector2(LADO, LADO)))
	var rects: Dictionary = _rects_de_decoracion(granja)
	for nombre: String in rects:
		var rect: Rect2 = rects[nombre]
		assert_false(rect.intersects(puerta), "%s tapa la puerta" % nombre)
		assert_false(rect.intersects(rect_campo), "%s tapa el campo" % nombre)
		assert_false(rect.intersects(rect_caballo), "%s tapa al caballo" % nombre)
		assert_true(interior.encloses(_huella(rect)), "%s pisa la cerca" % nombre)
		for rect_porton: Rect2 in rects_porton:
			assert_false(rect.intersects(rect_porton), "%s tapa el portón" % nombre)


func test_el_fondo_usa_la_textura_nevada() -> void:
	var granja := _navidad()
	assert_eq((granja.get_node("Fondo") as Sprite2D).texture, PASTO_NEVADO)


func test_el_sendero_lleva_textura_nevada_y_bordes_de_nieve() -> void:
	var sendero := _navidad().get_node("Sendero") as Sendero
	assert_eq(sendero.textura, SENDERO_NEVADO)
	assert_not_null(sendero.textura_borde)


func test_la_tierra_del_cultivo_no_cambia() -> void:
	var campo := _navidad().get_node("CampoCultivo") as CampoCultivo
	for parcela: Node in campo.get_children():
		var suelo := parcela.get_node("Suelo") as Sprite2D
		assert_true(SUELOS_DE_TIERRA.has(suelo.texture), "la tierra sigue siendo café")


func test_los_arboles_y_arbustos_del_bosque_llevan_nieve() -> void:
	var decorados: Array[Decorado] = _arboles_y_arbustos(_navidad())
	var arboles: int = 0
	var arbustos: int = 0
	for decorado: Decorado in decorados:
		var textura: Texture2D = (decorado.get_node("Sprite2D") as Sprite2D).texture
		if decorado.scene_file_path.ends_with("arbol.tscn"):
			arboles += 1
			assert_true(ARBOLES_NEVADOS.has(textura), "árbol con nieve")
		elif decorado.scene_file_path.ends_with("arbusto.tscn"):
			arbustos += 1
			assert_eq(textura, ARBUSTO_NEVADO)
	assert_gt(arboles, 3)
	assert_gt(arbustos, 0)


func test_el_bosque_se_mece_con_el_viento_de_las_rafagas() -> void:
	var granja := _navidad()
	var clima := granja.get_node("Jugador/Camera2D/ClimaNavidad") as ClimaNavidad
	var arbol: Decorado = null
	for decorado: Decorado in _arboles_y_arbustos(granja):
		if decorado.scene_file_path.ends_with("arbol.tscn"):
			arbol = decorado
			break
	var mecer := arbol.get_node("MecerConViento") as MecerConViento
	await wait_seconds(1.3)
	assert_eq(mecer.fuente, clima, "el árbol encontró el viento del clima")
	clima.velocidad_viento = Vector2(clima.datos.fuerza_rafaga_max, 0)
	await wait_seconds(1.0)
	assert_gt((arbol.get_node("Sprite2D") as Sprite2D).skew, 0.03)


func test_dentro_de_la_casa_no_caen_bolas_y_fuera_si() -> void:
	var granja := _navidad()
	var jugador := granja.get_node("Jugador") as Jugador
	var clima := granja.get_node("Jugador/Camera2D/ClimaNavidad") as ClimaNavidad
	var bolas := clima.get_node("Bolas") as CPUParticles2D
	await wait_physics_frames(2)
	assert_true(bolas.visible, "en el exterior caen bolas")
	var afuera: Vector2 = jugador.global_position
	jugador.global_position = (
		(granja.get_node("Interior/MarcadorEntrada") as Node2D).global_position
	)
	await wait_physics_frames(3)
	assert_false(bolas.visible, "dentro de la casa no caen bolas")
	assert_false((clima.get_node("Hilos") as CPUParticles2D).visible)
	jugador.global_position = afuera
	await wait_physics_frames(3)
	assert_true(bolas.visible)


func test_la_novena_esta_en_un_claro_lejos_de_la_casa_y_del_lote() -> void:
	var granja := _navidad()
	var novena := granja.get_node("Novena") as Novena
	var casa := granja.get_node("Casa") as Node2D
	assert_gt(novena.global_position.distance_to(casa.global_position), 400.0)
	var cerramiento := granja.get_node("Cerramiento") as Cerramiento
	var lote: Rect2 = Rect2(MedidasMundo.a_pixeles(cerramiento.area))
	var ocupa: Rect2 = MARGEN_NOVENA
	ocupa.position += novena.global_position
	assert_false(ocupa.intersects(lote), "fuera del lote")
	for decorado: Decorado in _arboles_y_arbustos(granja):
		assert_false(ocupa.has_point(decorado.global_position), "sin árboles en el claro")


func test_el_jugador_camina_de_la_casa_a_la_novena_por_el_sendero_sin_atascarse() -> void:
	var granja := _navidad()
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.control_manual = false
	jugador.velocidad = VELOCIDAD_DE_PRUEBA
	jugador.global_position = (granja.get_node("Casa/MarcadorSalida") as Node2D).global_position
	await wait_physics_frames(2)
	for punto: Vector2 in RUTA_CASA_A_NOVENA:
		var llego: bool = await _ir_a(jugador, punto)
		assert_true(llego, "llegó a %s (quedó en %s)" % [punto, jugador.global_position])
		if not llego:
			return


func test_pulsar_e_en_la_novena_da_la_bienvenida() -> void:
	var granja := _navidad()
	var novena := granja.get_node("Novena") as Novena
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.control_manual = false
	jugador.global_position = novena.to_global(Vector2(0, 74))
	jugador.mirar_hacia(Vector2.UP)
	await wait_physics_frames(3)
	assert_true(jugador.interactuar())
	var globo: GloboDialogo = novena.elfo_de_bienvenida().globo_actual()
	assert_eq(globo.texto(), novena.guion.bienvenida)


# --- Navidad DESACTIVADA ---------------------------------------------------------------


func test_sin_navidad_la_decoracion_el_clima_y_la_novena_quedan_ocultos() -> void:
	var granja := _sin_navidad()
	for pieza: Node in granja.get_node("DecoracionNavidad").get_children():
		assert_false((pieza as Node2D).visible, "%s se oculta" % pieza.name)
	assert_false((granja.get_node("Jugador/Camera2D/ClimaNavidad") as Node2D).visible)
	var novena := granja.get_node("Novena") as Novena
	assert_false(novena.visible)
	assert_false(novena.esta_activa())


func test_sin_navidad_el_pasto_vuelve_a_ser_verde() -> void:
	var granja := _sin_navidad()
	assert_eq((granja.get_node("Fondo") as Sprite2D).texture, PASTO)
	var sendero := granja.get_node("Sendero") as Sendero
	assert_eq(sendero.textura, SENDERO)
	assert_null(sendero.textura_borde)


func test_sin_navidad_el_bosque_no_lleva_nieve() -> void:
	for decorado: Decorado in _arboles_y_arbustos(_sin_navidad()):
		var textura: Texture2D = (decorado.get_node("Sprite2D") as Sprite2D).texture
		assert_false(ARBOLES_NEVADOS.has(textura))
		assert_ne(textura, ARBUSTO_NEVADO)


func test_sin_navidad_la_decoracion_no_colisiona() -> void:
	var granja := _sin_navidad()
	for cuerpo: Node in granja.get_node("DecoracionNavidad").find_children("*", "StaticBody2D"):
		assert_eq((cuerpo as StaticBody2D).collision_layer, 0)


func test_sin_navidad_un_jugador_frente_a_la_novena_no_interactua() -> void:
	var granja := _sin_navidad()
	var novena := granja.get_node("Novena") as Novena
	var jugador := granja.get_node("Jugador") as Jugador
	jugador.control_manual = false
	jugador.global_position = novena.to_global(Vector2(0, 74))
	jugador.mirar_hacia(Vector2.UP)
	await wait_physics_frames(3)
	assert_false(jugador.interactuar())
