extends GutTest

const ESCENA: PackedScene = preload("res://scenes/mundo/granja.tscn")
const FECHA_SIN_TEMPORADA: Dictionary = {"year": 2026, "month": 7, "day": 4}
const COLUMNAS: int = 6
const FILAS: int = 4
const LADO_CELDA: int = 32
const TIEMPO_ESPERA: float = 3.0

var _granja: Node2D
var _jugador: Jugador
var _transicion: TransicionDormir


func before_each() -> void:
	TemporadaNavidad.fecha_forzada = FECHA_SIN_TEMPORADA
	EstadoJuego.nueva_partida()
	_granja = ESCENA.instantiate() as Node2D
	add_child_autofree(_granja)
	_jugador = _granja.get_node("Jugador") as Jugador
	_jugador.control_manual = false
	_transicion = _granja.get_node("TransicionDormir") as TransicionDormir
	_transicion.duracion_fundido = 0.05
	_transicion.duracion_texto = 0.05


func after_each() -> void:
	TemporadaNavidad.fecha_forzada = {}
	get_tree().paused = false
	EstadoJuego.nueva_partida()


func _ubicar_frente_a(puerta: Puerta, direccion: Vector2) -> void:
	_jugador.global_position = puerta.global_position - direccion * 20.0
	_jugador.mirar_hacia(direccion)


func _esperar_libre() -> void:
	await wait_until(func() -> bool: return not _jugador.movimiento_bloqueado, 2.0)


func _usar_puerta(puerta: Puerta, direccion: Vector2) -> void:
	_ubicar_frente_a(puerta, direccion)
	await wait_physics_frames(3)
	await _esperar_libre()
	assert_true(_jugador.interactuar())
	await wait_for_signal(_transicion.transicion_terminada, TIEMPO_ESPERA)


func test_la_granja_tiene_reloj_transicion_casa_e_interior() -> void:
	assert_not_null(_granja.get_node("RelojMundo") as RelojMundo)
	assert_not_null(_granja.get_node("TransicionDormir") as TransicionDormir)
	assert_not_null(_granja.get_node("Casa") as StaticBody2D)
	assert_not_null(_granja.get_node("Interior/Cama") as Cama)
	assert_null(_granja.get_node_or_null("Cama"), "la cama está dentro de la casa")


func test_el_hud_de_la_granja_muestra_el_calendario() -> void:
	var etiqueta := _granja.get_node("HUD/%EtiquetaCalendario") as Label
	assert_eq(etiqueta.text, "Día 1 · 06:00 · Lluvias")
	EstadoJuego.calendario.avanzar(30.0)
	assert_eq(etiqueta.text, "Día 1 · 06:30 · Lluvias")


func test_la_casa_esta_fuera_del_campo_y_el_interior_lejos_del_mapa() -> void:
	var campo := _granja.get_node("CampoCultivo") as Node2D
	var casa := _granja.get_node("Casa") as Node2D
	var area_campo := Rect2(campo.position, Vector2(COLUMNAS, FILAS) * LADO_CELDA)
	var area_casa := Rect2(casa.position - Vector2(48, 48), Vector2(96, 96))
	assert_false(area_campo.intersects(area_casa))
	var interior := _granja.get_node("Interior") as Node2D
	assert_gt(interior.position.distance_to(casa.position), 1000.0)


func test_la_puerta_lleva_dentro_de_la_casa_y_la_salida_de_vuelta() -> void:
	var puerta := _granja.get_node("Casa/Puerta") as Puerta
	var salida := _granja.get_node("Interior/PuertaSalida") as Puerta
	await _usar_puerta(puerta, Vector2.UP)
	var entrada := _granja.get_node("Interior/MarcadorEntrada") as Marker2D
	assert_eq(_jugador.global_position, entrada.global_position)
	await _usar_puerta(salida, Vector2.DOWN)
	var afuera := _granja.get_node("Casa/MarcadorSalida") as Marker2D
	assert_eq(_jugador.global_position, afuera.global_position)
	assert_false(get_tree().paused)


func test_las_parcelas_conservan_su_estado_al_entrar_y_salir() -> void:
	var vista := _granja.get_node("CampoCultivo").get_child(0) as ParcelaVista
	vista.parcela.preparar()
	await _usar_puerta(_granja.get_node("Casa/Puerta") as Puerta, Vector2.UP)
	await _usar_puerta(_granja.get_node("Interior/PuertaSalida") as Puerta, Vector2.DOWN)
	assert_ne(vista.parcela.suelo, Parcela.Suelo.SIN_PREPARAR)


func test_dormir_dentro_de_la_casa_avanza_el_dia_y_las_parcelas() -> void:
	var vista := _granja.get_node("CampoCultivo").get_child(0) as ParcelaVista
	vista.parcela.preparar()
	vista.parcela.sembrar(EstadoJuego.CULTIVO_INICIAL)
	vista.parcela.regar()
	await _usar_puerta(_granja.get_node("Casa/Puerta") as Puerta, Vector2.UP)
	var cama := _granja.get_node("Interior/Cama") as Cama
	_jugador.global_position = cama.global_position + Vector2(30, 0)
	_jugador.mirar_hacia(Vector2.LEFT)
	await wait_physics_frames(3)
	await _esperar_libre()
	assert_true(_jugador.interactuar())
	await wait_for_signal(_transicion.transicion_terminada, TIEMPO_ESPERA)
	assert_eq(EstadoJuego.calendario.dia, 2)
	var consumo: float = vista.parcela.planta.etapa().consumo_agua_diario
	assert_almost_eq(vista.parcela.agua, 1.0 - consumo, 0.001, "la tierra se secó al pasar el día")
	assert_eq(
		(_granja.get_node("HUD/%EtiquetaCalendario") as Label).text, "Día 2 · 06:00 · Lluvias"
	)


func test_el_traslado_reinicia_el_suavizado_de_la_camara() -> void:
	var camara := _granja.get_node("Jugador/Camera2D") as Camera2D
	await _usar_puerta(_granja.get_node("Casa/Puerta") as Puerta, Vector2.UP)
	var destino: Vector2 = _jugador.global_position
	assert_lt(camara.get_screen_center_position().distance_to(destino), 1.0)


func test_el_jugador_no_se_mueve_durante_la_transicion() -> void:
	var inicio: Vector2 = _jugador.position
	BusEventos.dormir_solicitado.emit()
	_jugador.entrada_externa = Vector2.RIGHT
	await wait_physics_frames(3)
	assert_eq(_jugador.position, inicio)
	await wait_for_signal(_transicion.transicion_terminada, TIEMPO_ESPERA)
	assert_eq(EstadoJuego.calendario.dia, 2)
