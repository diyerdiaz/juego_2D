extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const ADOQUIN: Texture2D = preload("res://assets/sprites/navidad/adoquin_nevado.png")
const FECHA_NAVIDENA: Dictionary = {"year": 2026, "month": 12, "day": 24}
const FECHA_DE_VERANO: Dictionary = {"year": 2026, "month": 7, "day": 4}
const CAPA_PARCELAS: int = 4
const MINIMO_FAROLITOS: int = 4
const GRUPO_ESTACIONALES: StringName = &"estacionales"
const LULO: DatosCultivo = preload("res://datos/cultivos/lulo.tres")

var _granja: Node2D


func before_each() -> void:
	EstadoJuego.nueva_partida()
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	TemporadaNavidad.modo = TemporadaNavidad.Modo.AUTOMATICO
	EstadoJuego.nueva_partida()


func _crear_granja(fecha: Dictionary) -> void:
	TemporadaNavidad.fecha_forzada = fecha
	_granja = ESCENA.instantiate() as Node2D
	add_child_autofree(_granja)


func _cambiar_fecha(fecha: Dictionary) -> void:
	TemporadaNavidad.fecha_forzada = fecha
	get_tree().call_group(GRUPO_ESTACIONALES, &"aplicar")


func _campo() -> Node2D:
	return _granja.get_node("CampoCultivo") as Node2D


func _camino() -> Node2D:
	return _granja.get_node("CaminoNavideno") as Node2D


func _parcelas() -> Array[ParcelaVista]:
	var vistas: Array[ParcelaVista] = []
	for hijo: Node in _campo().get_children():
		if hijo is ParcelaVista:
			vistas.append(hijo as ParcelaVista)
	return vistas


func test_en_navidad_se_ve_el_camino_y_se_oculta_el_cultivo() -> void:
	_crear_granja(FECHA_NAVIDENA)
	assert_true(_camino().visible)
	assert_false(_campo().visible)


func test_fuera_de_navidad_se_ve_el_cultivo_y_se_oculta_el_camino() -> void:
	_crear_granja(FECHA_DE_VERANO)
	assert_false(_camino().visible)
	assert_true(_campo().visible)


func test_en_navidad_las_parcelas_no_tienen_colision_ni_interaccion() -> void:
	_crear_granja(FECHA_NAVIDENA)
	assert_eq(_parcelas().size(), 24)
	for vista: ParcelaVista in _parcelas():
		assert_eq(vista.collision_layer, 0, "sin capa no hay interacción")
		assert_false(vista.can_process())


func test_fuera_de_navidad_las_parcelas_conservan_su_capa_de_interaccion() -> void:
	_crear_granja(FECHA_DE_VERANO)
	for vista: ParcelaVista in _parcelas():
		assert_eq(vista.collision_layer, CAPA_PARCELAS)


func test_el_jugador_no_puede_usar_la_herramienta_sobre_el_camino() -> void:
	_crear_granja(FECHA_NAVIDENA)
	var jugador := _granja.get_node("Jugador") as Jugador
	var vista: ParcelaVista = _parcelas()[0]
	jugador.position = vista.position + Vector2(-24, 0)
	jugador.mirar_hacia(Vector2.RIGHT)
	await wait_physics_frames(3)
	assert_false(jugador.usar_herramienta())
	assert_eq(vista.parcela.suelo, Parcela.Suelo.SIN_PREPARAR)


func test_el_camino_vuelve_al_cultivo_al_cambiar_la_fecha() -> void:
	_crear_granja(FECHA_NAVIDENA)
	_cambiar_fecha(FECHA_DE_VERANO)
	assert_true(_campo().visible)
	assert_false(_camino().visible)
	for vista: ParcelaVista in _parcelas():
		assert_eq(vista.collision_layer, CAPA_PARCELAS)
	_cambiar_fecha(FECHA_NAVIDENA)
	assert_true(_camino().visible)
	assert_false(_campo().visible)


func test_las_parcelas_reaparecen_exactamente_como_estaban() -> void:
	_crear_granja(FECHA_DE_VERANO)
	var vista: ParcelaVista = _parcelas()[0]
	vista.parcela.preparar()
	vista.parcela.sembrar(LULO)
	vista.parcela.regar()
	var agua: float = vista.parcela.agua
	var planta: Planta = vista.parcela.planta
	_cambiar_fecha(FECHA_NAVIDENA)
	BusEventos.dia_cambiado.emit()
	_cambiar_fecha(FECHA_DE_VERANO)
	assert_same(vista.parcela.planta, planta, "la planta no se destruye")
	assert_eq(vista.parcela.agua, agua)
	assert_eq(vista.parcela.planta.edad_dias, 0, "no envejece mientras está el camino")
	assert_eq(vista.parcela.suelo, Parcela.Suelo.PREPARADA)


func test_el_camino_cubre_el_campo_con_adoquines() -> void:
	_crear_granja(FECHA_NAVIDENA)
	var sendero := _camino().get_node("Sendero") as Sendero
	assert_eq(sendero.textura, ADOQUIN)
	for fila: int in _campo().get("filas") as int:
		for columna: int in _campo().get("columnas") as int:
			assert_true(sendero.contiene(Vector2i(columna, fila)), "celda %d,%d" % [columna, fila])


func test_el_camino_tiene_farolitos_guirnaldas_y_arbolitos() -> void:
	_crear_granja(FECHA_NAVIDENA)
	assert_gte(_camino().find_children("Farolito*", "", true, false).size(), MINIMO_FAROLITOS)
	assert_gt(_camino().find_children("Guirnalda*", "", true, false).size(), 0)
	assert_gt(_camino().find_children("Arbolito*", "", true, false).size(), 0)


func test_la_decoracion_del_camino_no_tiene_colision_fuera_de_navidad() -> void:
	_crear_granja(FECHA_DE_VERANO)
	for cuerpo: Node in _camino().find_children("*", "CollisionObject2D", true, false):
		assert_eq((cuerpo as CollisionObject2D).collision_layer, 0)


func test_la_vista_previa_de_un_evento_de_diciembre_muestra_el_camino() -> void:
	_crear_granja(FECHA_DE_VERANO)
	var gestor := _granja.get_node("GestorEventos") as GestorEventos
	gestor.lanzar_vista_previa(RegistroEventos.buscar(&"velitas"))
	assert_true(_camino().visible)
	assert_false(_campo().visible)


func test_la_vista_previa_de_un_evento_de_verano_muestra_el_cultivo() -> void:
	_crear_granja(FECHA_NAVIDENA)
	var verano := DatosEventoFestivo.new()
	verano.id = &"verano"
	verano.nombre = "Verano"
	verano.mes = 7
	verano.dia = 4
	verano.escena = RegistroEventos.buscar(&"velitas").escena
	var gestor := _granja.get_node("GestorEventos") as GestorEventos
	gestor.lanzar_vista_previa(verano)
	assert_false(_camino().visible)
	assert_true(_campo().visible)
